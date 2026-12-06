import '../domain/notification_settings.dart';
import 'in_app_alert_gateway.dart';

/// Version mobile : jamais utilisée (notifications natives).
class BrowserAlertPlayer implements AlertPlayer {
  @override
  Future<bool> play(AlertSound sound) async => false;
  @override
  void stop() {}
  @override
  Future<void> requestSystemNotifications() async {}
  @override
  void showSystemNotification(String title, String body) {}
}
