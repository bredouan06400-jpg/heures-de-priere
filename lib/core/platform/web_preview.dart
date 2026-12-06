import '../../features/home_widget/application/home_widget_sync.dart';
import '../../features/home_widget/data/home_widget_gateway.dart';
import '../../features/notifications/application/background_tasks.dart';
import '../../features/notifications/application/notification_controller.dart';
import '../../features/notifications/application/notification_job.dart';
import '../../features/notifications/data/browser_alert_player_stub.dart'
    if (dart.library.js_interop) '../../features/notifications/data/browser_alert_player_web.dart';
import '../../features/notifications/data/in_app_alert_gateway.dart';
import '../../features/notifications/data/push_client_stub.dart'
    if (dart.library.js_interop) '../../features/notifications/data/push_client_web.dart';
import '../../features/qibla/data/browser_compass_stub.dart'
    if (dart.library.js_interop) '../../features/qibla/data/browser_compass_web.dart';
import '../../features/qibla/data/heading_service.dart';
import '../app_links.dart';

/// Aperçu dans un navigateur (version web publiée sur GitHub Pages).
///
/// Les fonctions propres au téléphone (tâches de fond, widget d’écran
/// d’accueil) n’existent pas dans un navigateur : elles sont remplacées par
/// des versions sans effet. Les alertes de prière et l’Adhan sont joués par
/// l’application elle-même, uniquement quand elle est ouverte. Les
/// horaires, le calendrier, l'export PDF, la boussole et la carte de la
/// Qibla (capteurs d’orientation du navigateur) et
/// « Apprendre la prière » fonctionnent normalement.
final webPreviewOverrides = [
  // Alertes et Adhan joués par l'application ouverte (voir InAppAlertGateway),
  // et notifications « application fermée » par le serveur, s'il existe.
  notificationGatewayProvider.overrideWithValue(
    InAppAlertGateway(
      BrowserAlertPlayer(),
      push: createPushClient(pushServerUrl),
    ),
  ),
  backgroundReschedulerProvider.overrideWithValue(
    const _WebBackgroundRescheduler(),
  ),
  homeWidgetGatewayProvider.overrideWithValue(const _WebHomeWidgetGateway()),
  headingSourceProvider.overrideWithValue(const _BrowserHeadingSource()),
];

class _WebBackgroundRescheduler extends BackgroundRescheduler {
  const _WebBackgroundRescheduler();

  @override
  Future<void> register(NotificationJobInput input) async {}
  @override
  Future<void> cancel() async {}
}

class _WebHomeWidgetGateway implements HomeWidgetGateway {
  const _WebHomeWidgetGateway();

  @override
  Future<void> publish(
    Map<String, Object?> snapshot,
    List<DateTime> updateTimes,
  ) async {}
  @override
  Future<void> clear() async {}
}

/// Boussole du navigateur (capteurs d’orientation du téléphone).
class _BrowserHeadingSource implements HeadingSource {
  const _BrowserHeadingSource();

  @override
  Stream<CompassReading> readings() => browserHeadings();
}
