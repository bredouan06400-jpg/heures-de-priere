import 'dart:ui' show Locale;

import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n_extensions.dart';
import '../../location/domain/place.dart';
import '../../prayer_times/application/prayer_providers.dart'
    show placeLocation;
import '../../prayer_times/domain/prayer_calculator.dart';
import '../../prayer_times/domain/prayer_settings.dart';
import '../data/notification_gateway.dart';
import '../domain/alert_planner.dart';
import '../domain/notification_settings.dart';

/// Tout ce qu'il faut pour (re)programmer les notifications, sous une forme
/// sérialisable : la même entrée sert à l'application et à la tâche de fond,
/// qui n'a ainsi pas besoin d'ouvrir la base Hive (non partageable entre
/// isolates).
class NotificationJobInput {
  const NotificationJobInput({
    required this.place,
    required this.prayerSettings,
    required this.notificationSettings,
    required this.languageCode,
  });

  factory NotificationJobInput.fromJson(Map<String, Object?> json) =>
      NotificationJobInput(
        place: Place.fromJson(json['place']! as Map<String, Object?>),
        prayerSettings: PrayerSettings.fromJson(
          json['prayerSettings']! as Map<String, Object?>,
        ),
        notificationSettings: NotificationSettings.fromJson(
          json['notificationSettings']! as Map<String, Object?>,
        ),
        languageCode: json['languageCode']! as String,
      );

  final Place place;

  /// Réglages effectifs (méthode automatique déjà résolue).
  final PrayerSettings prayerSettings;
  final NotificationSettings notificationSettings;
  final String languageCode;

  Map<String, Object?> toJson() => {
    'place': place.toJson(),
    'prayerSettings': prayerSettings.toJson(),
    'notificationSettings': notificationSettings.toJson(),
    'languageCode': languageCode,
  };
}

/// Calcule les alertes des prochains jours et les transforme en notifications.
List<AlertRequest> buildAlertRequests(
  NotificationJobInput input, {
  required DateTime now,
  required bool isIOS,
}) {
  final location = placeLocation(input.place);
  final localNow = tz.TZDateTime.from(now, location);
  const calculator = PrayerCalculator();
  final days = [
    for (var i = 0; i < planningDays; i++)
      // DateTime normalise le passage au mois / à l'année suivant(e).
      if (DateTime(localNow.year, localNow.month, localNow.day + i)
          case final d)
        calculator.compute(
          latitude: input.place.latitude,
          longitude: input.place.longitude,
          location: location,
          year: d.year,
          month: d.month,
          day: d.day,
          settings: input.prayerSettings,
        ),
  ];
  final alerts = planAlerts(
    now: now,
    days: days,
    settings: input.notificationSettings,
    limit: isIOS ? iosPendingLimit : androidPendingLimit,
  );
  final l = lookupAppLocalizations(Locale(input.languageCode));
  final lang = input.languageCode;
  final placeName = input.place.localizedName(lang);
  return [
    for (final a in alerts)
      _request(a, l, lang, placeName, input.notificationSettings),
  ];
}

AlertRequest _request(
  PlannedAlert a,
  AppLocalizations l,
  String lang,
  String placeName,
  NotificationSettings settings,
) {
  final prayer = a.prayer.label(l);
  final time = DateFormat.Hm(lang).format(a.prayerTime);
  final String title;
  final String body;
  if (a.isReminder) {
    title = l.notifReminderTitle(prayer, settings.reminderMinutes.toString());
    body = l.notifReminderBody(prayer, time);
  } else if (a.prayer == PrayerName.sunrise) {
    title = '$prayer · $time';
    body = l.notifSunriseBody(placeName);
  } else {
    title = '$prayer · $time';
    body = l.notifPrayerBody(prayer, placeName);
  }
  return AlertRequest(
    id: a.id,
    when: a.when,
    title: title,
    body: body,
    sound: a.sound,
    isReminder: a.isReminder,
    bypassDnd: settings.bypassDnd && !a.isReminder,
  );
}

/// Reprogramme toutes les notifications (application ou tâche de fond).
Future<int> runNotificationJob(
  NotificationJobInput input,
  NotificationGateway gateway, {
  required DateTime now,
  required bool isIOS,
}) async {
  if (!input.notificationSettings.masterEnabled) {
    await gateway.cancelAll();
    return 0;
  }
  final requests = buildAlertRequests(input, now: now, isIOS: isIOS);
  await gateway.replaceAll(requests);
  return requests.length;
}
