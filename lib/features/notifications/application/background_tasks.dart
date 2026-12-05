import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:workmanager/workmanager.dart';

import '../../home_widget/application/home_widget_sync.dart';
import '../../home_widget/data/home_widget_gateway.dart';
import '../data/notification_gateway.dart';
import 'notification_job.dart';

/// Nom unique de la tâche périodique. Sur iOS, il doit figurer dans
/// `BGTaskSchedulerPermittedIdentifiers` (Info.plist).
const rescheduleTaskName = 'com.heuresdepriere.reschedule';

/// Fréquence souhaitée ; le système peut la retarder (Doze, Background
/// App Refresh). Les alertes étant programmées une semaine à l'avance, un
/// retard de quelques heures, voire jours, reste sans conséquence.
const rescheduleFrequency = Duration(hours: 12);

/// Point d'entrée de la tâche de fond (isolate séparé, sans interface).
@pragma('vm:entry-point')
void notificationCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      tzdata.initializeTimeZones();
      final raw = inputData?['job'];
      if (raw is! String) return true;
      final input = NotificationJobInput.fromJson(
        jsonDecode(raw) as Map<String, Object?>,
      );
      await initializeDateFormatting(input.languageCode);
      await runNotificationJob(
        input,
        LocalNotificationGateway(),
        now: DateTime.now(),
        isIOS: defaultTargetPlatform == TargetPlatform.iOS,
      );
      // Le widget d'écran d'accueil profite du même passage pour avancer
      // d'une semaine, même si l'application reste fermée.
      try {
        await publishWidget(
          const PluginHomeWidgetGateway(),
          place: input.place,
          settings: input.prayerSettings,
          languageCode: input.languageCode,
          now: DateTime.now(),
        );
      } on Object catch (e) {
        debugPrint('Widget non mis à jour en arrière-plan : $e');
      }
      return true;
    } on Object catch (e) {
      debugPrint('Reprogrammation en arrière-plan impossible : $e');
      return false; // le système réessaiera plus tard
    }
  });
}

/// Enregistrement de la tâche périodique (côté application).
class BackgroundRescheduler {
  const BackgroundRescheduler();

  static bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await Workmanager().initialize(notificationCallbackDispatcher);
    _initialized = true;
  }

  /// (Re)déclare la tâche avec les données à jour : elle les relira lors de
  /// ses prochaines exécutions.
  Future<void> register(NotificationJobInput input) async {
    await _ensureInitialized();
    await Workmanager().registerPeriodicTask(
      rescheduleTaskName,
      rescheduleTaskName,
      frequency: rescheduleFrequency,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      inputData: {'job': jsonEncode(input.toJson())},
    );
  }

  Future<void> cancel() async {
    await _ensureInitialized();
    await Workmanager().cancelByUniqueName(rescheduleTaskName);
  }
}
