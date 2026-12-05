import '../../features/home_widget/application/home_widget_sync.dart';
import '../../features/home_widget/data/home_widget_gateway.dart';
import '../../features/notifications/application/background_tasks.dart';
import '../../features/notifications/application/notification_controller.dart';
import '../../features/notifications/application/notification_job.dart';
import '../../features/notifications/data/notification_gateway.dart';
import '../../features/qibla/data/heading_service.dart';

/// Aperçu dans un navigateur (version web publiée sur GitHub Pages).
///
/// Les fonctions propres au téléphone (notifications programmées, tâches de
/// fond, widget d'écran d'accueil, boussole) n'existent pas dans un
/// navigateur : elles sont remplacées par des versions sans effet. Les
/// horaires, le calendrier, l'export PDF, la carte de la Qibla et
/// « Apprendre la prière » fonctionnent normalement.
final webPreviewOverrides = [
  notificationGatewayProvider.overrideWithValue(
    const _WebNotificationGateway(),
  ),
  backgroundReschedulerProvider.overrideWithValue(
    const _WebBackgroundRescheduler(),
  ),
  homeWidgetGatewayProvider.overrideWithValue(const _WebHomeWidgetGateway()),
  headingSourceProvider.overrideWithValue(const _NoCompassHeadingSource()),
];

class _WebNotificationGateway implements NotificationGateway {
  const _WebNotificationGateway();

  @override
  Future<void> replaceAll(List<AlertRequest> alerts) async {}
  @override
  Future<void> showNow(AlertRequest alert) async {}
  @override
  Future<void> cancelAll() async {}
  @override
  Future<NotificationPermissions> permissions() async =>
      const NotificationPermissions(
        notifications: false,
        exactAlarms: true,
        batteryUnrestricted: true,
        dndAccess: true,
      );
  @override
  Future<bool> requestNotifications() async => false;
  @override
  Future<void> requestExactAlarms() async {}
  @override
  Future<void> requestDndAccess() async {}
  @override
  Future<void> requestBatteryUnrestricted() async {}
}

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

/// Pas de boussole : l'écran Qibla propose directement la carte.
class _NoCompassHeadingSource implements HeadingSource {
  const _NoCompassHeadingSource();

  @override
  Stream<CompassReading> readings() =>
      Stream.error(const CompassUnavailableException());
}
