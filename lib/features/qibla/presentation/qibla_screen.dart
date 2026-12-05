import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/l10n_extensions.dart';
import '../application/qibla_providers.dart';
import 'calibration_sheet.dart';
import 'compass_dial.dart';
import 'qibla_map_screen.dart';

/// Onglet Qibla : boussole en temps réel.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({required this.active, super.key});

  /// Vrai quand l'onglet est visible : le capteur n'est écouté qu'à ce moment
  /// (économie de batterie).
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.languageCode;
    final theme = Theme.of(context);
    final qibla = ref.watch(qiblaInfoProvider);

    void openMap() => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const QiblaMapScreen()));

    return Scaffold(
      appBar: AppBar(
        title: Text(l.qiblaTitle),
        actions: [
          IconButton(
            tooltip: l.calibrate,
            icon: const Icon(Icons.screen_rotation_alt),
            onPressed: () => showCalibrationSheet(context),
          ),
          IconButton(
            tooltip: l.openQiblaMap,
            icon: const Icon(Icons.map_outlined),
            onPressed: openMap,
          ),
        ],
      ),
      body: qibla == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  l.qiblaBearing(
                    Formats.number(qibla.bearing, lang, decimals: 1),
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  l.distanceToMecca(Formats.number(qibla.distanceKm, lang)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (active)
                  _LiveCompass(onOpenMap: openMap)
                else
                  const SizedBox(height: 320),
              ],
            ),
    );
  }
}

class _LiveCompass extends ConsumerWidget {
  const _LiveCompass({required this.onOpenMap});

  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.languageCode;
    final theme = Theme.of(context);

    // Vibration légère au moment où le téléphone s'aligne sur la Qibla.
    ref.listen(compassStateProvider, (previous, next) {
      final wasAligned = previous?.value?.aligned ?? false;
      if (next.value?.aligned == true && !wasAligned) {
        HapticFeedback.mediumImpact();
      }
    });

    // Aperçu web sur Safari : l'accès aux capteurs doit d'abord être autorisé.
    final permission = ref.watch(compassPermissionProvider);
    if (!permission.allowsReading) {
      return _PermissionNeeded(
        denied: permission == CompassPermission.denied,
        onOpenMap: onOpenMap,
      );
    }

    final async = ref.watch(compassStateProvider);
    return async.when(
      loading: () => const SizedBox(
        height: 320,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _Unavailable(onOpenMap: onOpenMap),
      data: (s) {
        final degrees = Formats.number(s.delta.abs(), lang);
        final status = s.aligned
            ? l.qiblaAligned
            : (s.delta > 0 ? l.turnRight(degrees) : l.turnLeft(degrees));
        return Column(
          children: [
            // Alerte en haut, pour être vue sans faire défiler l'écran.
            if (s.needsCalibration)
              Card(
                color: theme.colorScheme.errorContainer,
                child: ListTile(
                  leading: Icon(
                    Icons.warning_amber_rounded,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  title: Text(
                    s.interference
                        ? l.interferenceWarning
                        : l.lowAccuracyWarning,
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                  trailing: TextButton(
                    onPressed: () => showCalibrationSheet(context),
                    child: Text(l.calibrate),
                  ),
                ),
              ),
            // Lecture en degrés : cap du téléphone, Qibla et écart.
            _DegreesReadout(state: s),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: CompassDial(
                heading: s.trueHeading,
                qiblaBearing: s.qiblaBearing,
                aligned: s.aligned,
                cardinals: [l.cardinalN, l.cardinalE, l.cardinalS, l.cardinalW],
                semanticLabel: l.compassDialLabel(
                  Formats.number(s.trueHeading, lang),
                  Formats.number(s.qiblaBearing, lang),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                status,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: s.aligned ? AppColors.aligned : null,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.holdFlat,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Text(
              l.compassAccuracy(s.accuracy.label(l)),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            Consumer(
              builder: (context, ref, _) => Text(
                l.declinationInfo(
                  Formats.number(
                    ref.watch(declinationProvider),
                    lang,
                    decimals: 1,
                  ),
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onOpenMap,
              icon: const Icon(Icons.map_outlined),
              label: Text(l.openQiblaMap),
            ),
          ],
        );
      },
    );
  }
}

/// Trois valeurs en degrés : où pointe le téléphone, où est la Qibla, et de
/// combien tourner (flèche dans le sens de la rotation).
class _DegreesReadout extends StatelessWidget {
  const _DegreesReadout({required this.state});

  final CompassState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final theme = Theme.of(context);
    final points = l.compassPoints.split(',');
    String deg(double v) => '${Formats.number(v, lang)}°';
    final delta = state.delta;
    final arrow = state.aligned ? '✓' : (delta > 0 ? '→' : '←');

    Widget tile(String label, String value, String detail, {Color? color}) =>
        Expanded(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(
                children: [
                  Text(label, style: theme.textTheme.labelMedium),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );

    return Row(
      children: [
        tile(
          l.compassHeadingLabel,
          deg(state.trueHeading),
          compassPointName(state.trueHeading, points),
        ),
        tile(
          l.compassQiblaLabel,
          deg(state.qiblaBearing),
          compassPointName(state.qiblaBearing, points),
          color: AppColors.gold,
        ),
        tile(
          l.compassDeltaLabel,
          deg(delta.abs()),
          arrow,
          color: state.aligned ? AppColors.aligned : null,
        ),
      ],
    );
  }
}

/// Nom du point cardinal le plus proche parmi 8 (N, NE, E…).
String compassPointName(double degrees, List<String> points) =>
    points[((degrees % 360 + 360) % 360 / 45).round() % 8];

/// Aperçu web sur Safari : bouton qui déclenche la demande d'accès aux
/// capteurs (elle ne peut s'afficher qu'à la suite d'un toucher).
class _PermissionNeeded extends ConsumerWidget {
  const _PermissionNeeded({required this.denied, required this.onOpenMap});

  final bool denied;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 8),
      child: Column(
        children: [
          Icon(
            denied ? Icons.explore_off_outlined : Icons.explore_outlined,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            denied ? l.compassPermissionDenied : l.compassPermissionInfo,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (!denied)
            FilledButton.icon(
              // Appel direct (sans attente) : Safari exige un geste.
              onPressed: () =>
                  ref.read(compassPermissionProvider.notifier).request(),
              icon: const Icon(Icons.explore),
              label: Text(l.compassEnable),
            ),
          TextButton.icon(
            onPressed: onOpenMap,
            icon: const Icon(Icons.map_outlined),
            label: Text(l.openQiblaMap),
          ),
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onOpenMap});

  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(Icons.explore_off_outlined, size: 64),
          const SizedBox(height: 16),
          Text(l.compassUnavailable, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onOpenMap,
            icon: const Icon(Icons.map_outlined),
            label: Text(l.openQiblaMap),
          ),
        ],
      ),
    );
  }
}
