import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/home_widget/application/home_widget_sync.dart';
import '../features/learn/presentation/learn_screen.dart';
import '../features/location/application/location_controller.dart';
import '../features/notifications/application/notification_controller.dart';
import '../features/notifications/data/in_app_alert_gateway.dart';
import '../features/notifications/data/notification_gateway.dart';
import '../features/prayer_times/presentation/prayer_times_screen.dart';
import '../features/qibla/presentation/qibla_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/share/presentation/share_screen.dart';
import 'l10n_extensions.dart';

/// Navigation par onglets : Horaires | Qibla | Apprendre | Partager | Réglages.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<AlertRequest>? _alerts;
  StreamSubscription<void>? _openedFromNotification;

  @override
  void initState() {
    super.initState();
    // Au retour dans l'application : mise à jour de la position si
    // l'utilisateur a activé l'option et a voyagé.
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) =>
          ref.read(locationControllerProvider.notifier).refreshIfTravelling(),
    );
    // Reprogramme les notifications à chaque changement de lieu ou de réglage
    // (et une première fois à l'ouverture).
    ref.listenManual(
      notificationJobInputProvider,
      (_, input) => ref.read(notificationSyncProvider).sync(input),
      fireImmediately: true,
    );
    // Aperçu web : les alertes sont jouées par l'application ouverte ; on les
    // affiche en bandeau avec un bouton pour arrêter l'Adhan.
    final gateway = ref.read(notificationGatewayProvider);
    if (gateway is InAppAlertGateway) {
      _alerts = gateway.fired.listen((a) => _showAlert(gateway, a));
      // Ouverture par un toucher sur une notification « application fermée ».
      _openedFromNotification = gateway.openedFromNotification.listen(
        (_) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => unawaited(_offerAdhan(gateway)),
        ),
      );
    }
    // Même chose pour le widget d'écran d'accueil.
    ref.listenManual(
      widgetInputProvider,
      (_, input) => ref.read(homeWidgetSyncProvider).sync(input),
      fireImmediately: true,
    );
  }

  /// Au retour dans l'application : position (si l'utilisateur voyage) et
  /// reprogrammation des jours suivants (limite iOS de 64 notifications).
  Future<void> _onResume() async {
    await ref.read(locationControllerProvider.notifier).refreshIfTravelling();
    if (!mounted) return;
    await ref
        .read(notificationSyncProvider)
        .sync(ref.read(notificationJobInputProvider));
    if (!mounted) return;
    // Recalcule la semaine affichée par le widget.
    await ref.read(homeWidgetSyncProvider).sync(ref.read(widgetInputProvider));
  }

  /// Bandeau en haut de l'écran : nom de la prière et bouton « Arrêter ».
  void _showAlert(InAppAlertGateway gateway, AlertRequest alert) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          leading: const Icon(Icons.notifications_active),
          content: Text(
            [alert.title, alert.body].join(String.fromCharCode(10)),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                gateway.stopSound();
                messenger.hideCurrentMaterialBanner();
              },
              child: Text(context.l10n.alertStop),
            ),
          ],
        ),
      );
  }

  /// Ouverture depuis une notification : on tente de lancer l'Adhan tout de
  /// suite (accepté si le navigateur garde l'autorisation de son, par exemple
  /// application déjà ouverte et touchée, ou sur ordinateur). Sinon (iPhone),
  /// le navigateur exige un toucher : un écran entier invite à toucher
  /// n'importe où, et ce toucher lance l'Adhan.
  Future<void> _offerAdhan(InAppAlertGateway gateway) async {
    if (!mounted) return;
    final started = await gateway.playAdhan();
    if (!mounted) return;
    if (!started) {
      final l = context.l10n;
      final scheme = Theme.of(context).colorScheme;
      final tapped = await showGeneralDialog<bool>(
        context: context,
        barrierLabel: l.adhanPlay,
        pageBuilder: (dialogContext, _, _) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Le son doit partir pendant le toucher lui-même : pas d'attente.
          onTap: () {
            unawaited(gateway.playAdhan());
            Navigator.of(dialogContext).pop(true);
          },
          child: Material(
            color: scheme.primary,
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.mosque_outlined,
                        size: 96,
                        color: scheme.onPrimary,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l.adhanOffer,
                        textAlign: TextAlign.center,
                        style: Theme.of(dialogContext).textTheme.headlineSmall
                            ?.copyWith(color: scheme.onPrimary),
                      ),
                      const SizedBox(height: 32),
                      Icon(
                        Icons.touch_app,
                        size: 64,
                        color: scheme.onPrimary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.adhanTapToPlay,
                        textAlign: TextAlign.center,
                        style: Theme.of(dialogContext).textTheme.titleLarge
                            ?.copyWith(color: scheme.onPrimary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      if (tapped != true || !mounted) return;
    }
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          leading: const Icon(Icons.mosque_outlined),
          content: Text(l.adhanOffer),
          actions: [
            TextButton(
              onPressed: () {
                gateway.stopSound();
                messenger.hideCurrentMaterialBanner();
              },
              child: Text(l.alertStop),
            ),
            FilledButton.icon(
              onPressed: () => unawaited(gateway.playAdhan()),
              icon: const Icon(Icons.play_arrow),
              label: Text(l.adhanPlay),
            ),
          ],
        ),
      );
  }

  @override
  void dispose() {
    _alerts?.cancel();
    _openedFromNotification?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const PrayerTimesScreen(),
          // La boussole n'écoute le capteur que lorsque l'onglet est visible.
          QiblaScreen(active: _index == 1),
          const LearnScreen(),
          const ShareScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.schedule_outlined),
            selectedIcon: const Icon(Icons.schedule),
            label: l.navTimes,
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: l.navQibla,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: l.navLearn,
          ),
          NavigationDestination(
            icon: const Icon(Icons.qr_code_2_outlined),
            selectedIcon: const Icon(Icons.qr_code_2),
            label: l.navShare,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l.navSettings,
          ),
        ],
      ),
    );
  }
}
