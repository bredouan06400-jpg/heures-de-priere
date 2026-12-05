import 'package:timezone/timezone.dart' as tz;

import '../../prayer_times/domain/prayer_calculator.dart';
import '../../prayer_times/domain/prayer_settings.dart';
import 'notification_settings.dart';

/// Une alerte à programmer.
class PlannedAlert {
  const PlannedAlert({
    required this.id,
    required this.prayer,
    required this.when,
    required this.prayerTime,
    required this.isReminder,
    required this.sound,
  });

  final int id;
  final PrayerName prayer;

  /// Instant de la notification (heure de la prière, ou avant pour un rappel).
  final tz.TZDateTime when;

  /// Heure de la prière elle-même.
  final tz.TZDateTime prayerTime;
  final bool isReminder;
  final AlertSound sound;
}

/// iOS n'accepte que 64 notifications programmées par application : on garde
/// une marge pour d'éventuelles notifications ponctuelles (test, etc.).
const int iosPendingLimit = 60;

/// Android tolère beaucoup plus d'alarmes, mais inutile d'aller au-delà
/// d'une semaine : l'application et la tâche de fond reprogramment souvent.
const int androidPendingLimit = 150;

/// Nombre de jours calculés à l'avance.
const int planningDays = 7;

/// Construit la liste des alertes à venir, triées par date, limitée à [limit].
///
/// [days] contient les horaires des jours consécutifs à partir d'aujourd'hui.
/// Les rappels sont ignorés lorsqu'ils tomberaient déjà dans le passé.
List<PlannedAlert> planAlerts({
  required DateTime now,
  required List<DayPrayerTimes> days,
  required NotificationSettings settings,
  required int limit,
}) {
  if (!settings.masterEnabled) return const [];
  final alerts = <PlannedAlert>[];
  for (final day in days) {
    for (final p in PrayerName.values) {
      if (!settings.isEnabled(p)) continue;
      final time = day[p];
      final sound = settings.soundFor(p);
      if (time.isAfter(now)) {
        alerts.add(
          PlannedAlert(
            id: 0,
            prayer: p,
            when: time,
            prayerTime: time,
            isReminder: false,
            sound: sound,
          ),
        );
      }
      if (settings.reminderMinutes > 0) {
        final reminder = time.subtract(
          Duration(minutes: settings.reminderMinutes),
        );
        if (reminder.isAfter(now)) {
          alerts.add(
            PlannedAlert(
              id: 0,
              prayer: p,
              when: reminder,
              prayerTime: time,
              isReminder: true,
              sound: AlertSounds.beep,
            ),
          );
        }
      }
    }
  }
  alerts.sort((a, b) => a.when.compareTo(b.when));
  final kept = alerts.take(limit).toList();
  // Identifiants stables dans l'ordre chronologique (tout est annulé puis
  // reprogrammé à chaque synchronisation, il suffit qu'ils soient uniques).
  return [
    for (var i = 0; i < kept.length; i++)
      PlannedAlert(
        id: firstAlertId + i,
        prayer: kept[i].prayer,
        when: kept[i].when,
        prayerTime: kept[i].prayerTime,
        isReminder: kept[i].isReminder,
        sound: kept[i].sound,
      ),
  ];
}

/// Les identifiants inférieurs sont réservés (notification de test).
const int firstAlertId = 1000;
const int testNotificationId = 1;
