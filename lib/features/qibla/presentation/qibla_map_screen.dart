import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/l10n_extensions.dart';
import '../../../shared/utils/geo_math.dart';
import '../../location/application/location_controller.dart';
import '../../location/data/gps_service.dart';
import '../../location/presentation/gps_feedback.dart' show showGpsFailure;
import '../application/qibla_providers.dart';
import '../domain/qibla_calculator.dart';

/// Qibla sur une carte OpenStreetMap : la route la plus courte (grand
/// cercle) vers la Kaaba, depuis la position exacte de l'utilisateur.
///
/// Pour une lecture précise sur le terrain :
/// - « Ma position exacte » relit le GPS et trace la ligne depuis ce point
///   (et non depuis le centre de la ville) ;
/// - zoom jusqu'au niveau des rues et des bâtiments ;
/// - avec la boussole, la carte tourne pour que le haut de l'écran
///   corresponde à la direction du téléphone : la ligne verte montre alors
///   la Qibla droit devant soi.
class QiblaMapScreen extends ConsumerStatefulWidget {
  const QiblaMapScreen({super.key});

  @override
  ConsumerState<QiblaMapScreen> createState() => _QiblaMapScreenState();
}

class _QiblaMapScreenState extends ConsumerState<QiblaMapScreen> {
  final _map = MapController();

  /// Position exacte lue sur cet écran (prioritaire sur le lieu choisi).
  LatLng? _exact;
  bool _locating = false;
  bool _followCompass = false;

  Future<void> _locate() async {
    setState(() => _locating = true);
    final result = await ref.read(gpsServiceProvider).currentPosition();
    if (!mounted) return;
    setState(() => _locating = false);
    if (result is GpsSuccess) {
      final p = LatLng(result.latitude, result.longitude);
      setState(() => _exact = p);
      _map.move(p, 18);
    } else if (result is GpsFailure) {
      await showGpsFailure(context, ref, result.reason);
    }
  }

  void _toggleFollow() {
    final permission = ref.read(compassPermissionProvider);
    if (permission == CompassPermission.required) {
      // Safari : la demande doit partir directement de ce toucher.
      ref.read(compassPermissionProvider.notifier).request();
    }
    setState(() => _followCompass = !_followCompass);
    if (!_followCompass) _map.rotate(0);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final place = ref.watch(currentPlaceProvider);
    final theme = Theme.of(context);
    if (place == null) return const Scaffold();

    final fromGps = _exact != null || place.fromGps;
    final user = _exact ?? LatLng(place.latitude, place.longitude);
    const kaaba = LatLng(kaabaLatitude, kaabaLongitude);
    final qibla = computeQibla(user.latitude, user.longitude);
    final route = splitAtAntimeridian(
      greatCirclePoints(
        user.latitude,
        user.longitude,
        kaabaLatitude,
        kaabaLongitude,
      ),
    );

    // Carte orientée selon le téléphone (haut de l'écran = direction visée).
    // Chaque nouvelle mesure reconstruit l'écran ; la rotation est appliquée
    // juste après l'affichage (la carte doit être prête).
    if (_followCompass && ref.watch(compassPermissionProvider).allowsReading) {
      final heading = ref.watch(compassStateProvider).value?.trueHeading;
      if (heading != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _followCompass) _map.rotate(-heading);
        });
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.qiblaMapTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              '${l.qiblaBearing(Formats.number(qibla.bearing, lang, decimals: 1))}'
              ' · ${l.distanceToMecca(Formats.number(qibla.distanceKm, lang))}',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              fromGps ? l.mapFromGps : l.mapFromCity(place.localizedName(lang)),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    // Centrée sur l'utilisateur : c'est la direction locale
                    // qui compte pour se repérer.
                    initialCenter: user,
                    initialZoom: 17,
                    minZoom: 2,
                    maxZoom: 19,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.heuresdepriere.heures_de_priere',
                      maxNativeZoom: 19,
                    ),
                    PolylineLayer(
                      polylines: [
                        for (final segment in route)
                          Polyline(
                            points: [
                              for (final p in segment) LatLng(p.lat, p.lng),
                            ],
                            strokeWidth: 5,
                            color: AppColors.green,
                            borderStrokeWidth: 2,
                            borderColor: Colors.white,
                          ),
                      ],
                    ),
                    MarkerLayer(
                      rotate: true,
                      markers: [
                        Marker(
                          point: user,
                          width: 44,
                          height: 44,
                          child: Semantics(
                            label: l.yourPosition,
                            child: Icon(
                              Icons.my_location,
                              color: theme.colorScheme.primary,
                              size: 32,
                            ),
                          ),
                        ),
                        Marker(
                          point: kaaba,
                          width: 44,
                          height: 44,
                          child: Semantics(
                            label: l.kaaba,
                            child: const _KaabaMarker(),
                          ),
                        ),
                      ],
                    ),
                    // Attribution exigée par la licence ODbL d'OpenStreetMap.
                    SimpleAttributionLayer.singleLink(
                      text: '© OpenStreetMap contributors',
                    ),
                  ],
                ),
                PositionedDirectional(
                  end: 12,
                  bottom: 48,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'follow',
                        tooltip: l.mapFollowCompass,
                        // Actif : fond doré et flèche de navigation.
                        backgroundColor: _followCompass ? AppColors.gold : null,
                        foregroundColor: _followCompass
                            ? const Color(0xFF1B1B1B)
                            : null,
                        onPressed: _toggleFollow,
                        child: Icon(
                          _followCompass ? Icons.navigation : Icons.explore,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FloatingActionButton.extended(
                        heroTag: 'locate',
                        onPressed: _locating ? null : _locate,
                        icon: _locating
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.gps_fixed),
                        label: Text(l.mapPrecisePosition),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              l.qiblaMapPrivacy,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _KaabaMarker extends StatelessWidget {
  const _KaabaMarker();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        border: Border.all(color: AppColors.gold, width: 3),
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}
