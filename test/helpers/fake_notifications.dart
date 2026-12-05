import 'package:heures_de_priere/features/notifications/application/background_tasks.dart';
import 'package:heures_de_priere/features/notifications/application/notification_job.dart';
import 'package:heures_de_priere/features/notifications/data/notification_gateway.dart';

/// Passerelle factice : enregistre ce qui aurait été programmé.
class FakeGateway implements NotificationGateway {
  List<AlertRequest>? scheduled;
  int cancelCount = 0;

  @override
  Future<void> replaceAll(List<AlertRequest> alerts) async =>
      scheduled = alerts;

  @override
  Future<void> cancelAll() async {
    cancelCount++;
    scheduled = const [];
  }

  final shown = <AlertRequest>[];

  @override
  Future<void> showNow(AlertRequest alert) async => shown.add(alert);

  @override
  Future<NotificationPermissions> permissions() async =>
      const NotificationPermissions(
        notifications: true,
        exactAlarms: true,
        batteryUnrestricted: true,
        dndAccess: true,
      );

  @override
  Future<bool> requestNotifications() async => true;

  @override
  Future<void> requestExactAlarms() async {}

  @override
  Future<void> requestDndAccess() async {}

  @override
  Future<void> requestBatteryUnrestricted() async {}
}

/// Tâche de fond factice (workmanager n'existe pas dans les tests).
class FakeRescheduler implements BackgroundRescheduler {
  NotificationJobInput? registered;
  int cancelCount = 0;

  @override
  Future<void> register(NotificationJobInput input) async => registered = input;

  @override
  Future<void> cancel() async {
    cancelCount++;
    registered = null;
  }
}
