import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/features/location/domain/place.dart';
import 'package:heures_de_priere/features/notifications/application/notification_job.dart';
import 'package:heures_de_priere/features/notifications/domain/alert_planner.dart';
import 'package:heures_de_priere/features/notifications/domain/notification_settings.dart';
import 'package:heures_de_priere/features/prayer_times/domain/prayer_calculator.dart';
import 'package:heures_de_priere/features/prayer_times/domain/prayer_settings.dart';
import 'package:heures_de_priere/shared/locale_resolution.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../helpers/fake_notifications.dart';

const _paris = Place(
  id: 2988507,
  name: 'Paris',
  nameFr: 'Paris',
  nameAr: 'باريس',
  countryCode: 'FR',
  latitude: 48.8566,
  longitude: 2.3522,
  timeZone: 'Europe/Paris',
);

const _enabled = NotificationSettings(masterEnabled: true);

List<DayPrayerTimes> _days(DateTime start, int count) {
  final location = tz.getLocation('Europe/Paris');
  const calc = PrayerCalculator();
  return [
    for (var i = 0; i < count; i++)
      calc.compute(
        latitude: _paris.latitude,
        longitude: _paris.longitude,
        location: location,
        year: start.year,
        month: start.month,
        day: start.day + i,
        settings: const PrayerSettings(method: CalculationMethodId.uoif),
      ),
  ];
}

void main() {
  setUpAll(() async {
    tzdata.initializeTimeZones();
    await initializeDateFormatting();
  });

  group('planAlerts', () {
    // Midi heure de Paris le 15 mars 2026 : Fajr et Shourouq sont passés.
    late tz.TZDateTime now;
    setUpAll(
      () =>
          now = tz.TZDateTime(tz.getLocation('Europe/Paris'), 2026, 3, 15, 12),
    );

    test('désactivé : aucune alerte', () {
      final alerts = planAlerts(
        now: now,
        days: _days(now, 7),
        settings: const NotificationSettings(),
        limit: 60,
      );
      expect(alerts, isEmpty);
    });

    test('5 prières par jour, sans les heures passées, triées', () {
      final alerts = planAlerts(
        now: now,
        days: _days(now, 7),
        settings: _enabled,
        limit: 1000,
      );
      // Aujourd'hui : Dhohr déjà passé ? À midi à Paris en mars, Dhohr est
      // vers 12 h 59 : il reste Dhohr, Asr, Maghrib, Icha (4) + 6 × 5.
      expect(alerts, hasLength(4 + 6 * 5));
      expect(alerts.every((a) => a.when.isAfter(now)), isTrue);
      expect(alerts.any((a) => a.prayer == PrayerName.sunrise), isFalse);
      for (var i = 1; i < alerts.length; i++) {
        expect(alerts[i].when.isAfter(alerts[i - 1].when), isTrue);
      }
      // Identifiants uniques, à partir de firstAlertId.
      expect(alerts.first.id, firstAlertId);
      expect(alerts.map((a) => a.id).toSet(), hasLength(alerts.length));
    });

    test('limite iOS respectée (60 au maximum)', () {
      final alerts = planAlerts(
        now: now,
        days: _days(now, 7),
        settings: _enabled.copyWith(
          enabled: {for (final p in PrayerName.values) p: true},
          reminderMinutes: 15,
        ),
        limit: iosPendingLimit,
      );
      expect(alerts, hasLength(iosPendingLimit));
      // On garde les plus proches, pas les plus lointaines.
      final last = alerts.last.when;
      expect(last.difference(now).inDays, lessThan(5));
    });

    test('rappels : X minutes avant, son bip, prière désactivée ignorée', () {
      final alerts = planAlerts(
        now: now,
        days: _days(now, 1),
        settings: _enabled.copyWith(
          enabled: {PrayerName.asr: true},
          reminderMinutes: 10,
          sounds: {PrayerName.asr: 'silent'},
        ),
        limit: 60,
      );
      expect(alerts, hasLength(2));
      final reminder = alerts.first;
      final prayer = alerts.last;
      expect(reminder.isReminder, isTrue);
      expect(reminder.sound.id, AlertSounds.beep.id);
      expect(
        prayer.when.difference(reminder.when),
        const Duration(minutes: 10),
      );
      expect(prayer.isReminder, isFalse);
      expect(prayer.sound.id, AlertSounds.silent.id);
    });
  });

  group('Sons', () {
    test('un Adhan absent du paquet n\'est pas proposé', () {
      for (final s in AlertSounds.available) {
        expect(s.bundled, isTrue);
      }
      // Un réglage pointant vers un son absent retombe sur le défaut.
      expect(AlertSounds.byId('adhan_makkah').bundled, isTrue);
      expect(AlertSounds.byId('inconnu').id, AlertSounds.defaultSound.id);
    });
  });

  group('Sérialisation', () {
    test('NotificationSettings aller-retour JSON', () {
      final s = _enabled.copyWith(
        enabled: {PrayerName.fajr: true, PrayerName.sunrise: true},
        sounds: {PrayerName.fajr: 'beep'},
        reminderMinutes: 15,
        bypassDnd: true,
      );
      final back = NotificationSettings.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>,
      );
      expect(back.masterEnabled, isTrue);
      expect(back.isEnabled(PrayerName.fajr), isTrue);
      expect(back.isEnabled(PrayerName.sunrise), isTrue);
      expect(back.isEnabled(PrayerName.isha), isFalse);
      expect(back.soundFor(PrayerName.fajr).id, 'beep');
      expect(back.reminderMinutes, 15);
      expect(back.bypassDnd, isTrue);
    });

    test('entrée de la tâche de fond aller-retour JSON', () {
      const input = NotificationJobInput(
        place: _paris,
        prayerSettings: PrayerSettings(method: CalculationMethodId.uoif),
        notificationSettings: _enabled,
        languageCode: 'ar',
      );
      final back = NotificationJobInput.fromJson(
        jsonDecode(jsonEncode(input.toJson())) as Map<String, Object?>,
      );
      expect(back.place.timeZone, 'Europe/Paris');
      expect(back.prayerSettings.method, CalculationMethodId.uoif);
      expect(back.notificationSettings.masterEnabled, isTrue);
      expect(back.languageCode, 'ar');
    });
  });

  group('Tâche de programmation', () {
    // 10 h UTC = 11 h à Paris le 15 mars 2026.
    final now = DateTime.utc(2026, 3, 15, 10);

    NotificationJobInput input(NotificationSettings s, [String lang = 'fr']) =>
        NotificationJobInput(
          place: _paris,
          prayerSettings: const PrayerSettings(
            method: CalculationMethodId.uoif,
          ),
          notificationSettings: s,
          languageCode: lang,
        );

    test('textes traduits et heure locale du lieu', () async {
      final gateway = FakeGateway();
      final count = await runNotificationJob(
        input(_enabled.copyWith(reminderMinutes: 5, bypassDnd: true)),
        gateway,
        now: now,
        isIOS: false,
      );
      final alerts = gateway.scheduled!;
      expect(count, alerts.length);
      final dhuhr = alerts.firstWhere(
        (a) => !a.isReminder && a.title.startsWith('Dhohr'),
      );
      expect(dhuhr.title, matches(RegExp(r'^Dhohr · 1[23]:\d\d$')));
      expect(dhuhr.body, contains('Paris'));
      expect(dhuhr.when!.location.name, 'Europe/Paris');
      expect(dhuhr.bypassDnd, isTrue);
      final reminder = alerts.firstWhere((a) => a.isReminder);
      expect(reminder.title, contains('5'));
      // Le rappel ne force jamais le mode « Ne pas déranger ».
      expect(reminder.bypassDnd, isFalse);
    });

    test('iOS : jamais plus de 60 alertes', () async {
      final gateway = FakeGateway();
      await runNotificationJob(
        input(
          _enabled.copyWith(
            enabled: {for (final p in PrayerName.values) p: true},
            reminderMinutes: 30,
          ),
        ),
        gateway,
        now: now,
        isIOS: true,
      );
      expect(gateway.scheduled, hasLength(iosPendingLimit));
    });

    test('arabe : textes en arabe', () async {
      final gateway = FakeGateway();
      await runNotificationJob(
        input(_enabled, 'ar'),
        gateway,
        now: now,
        isIOS: false,
      );
      expect(gateway.scheduled!.first.body, contains('باريس'));
    });

    test('désactivé : tout est annulé', () async {
      final gateway = FakeGateway();
      final count = await runNotificationJob(
        input(const NotificationSettings()),
        gateway,
        now: now,
        isIOS: false,
      );
      expect(count, 0);
      expect(gateway.cancelCount, 1);
    });
  });

  group('Langue', () {
    test('choix explicite, puis langue du téléphone, sinon anglais', () {
      expect(resolveLanguageCode('ar', const [Locale('fr')]), 'ar');
      expect(
        resolveLanguageCode(null, const [Locale('de'), Locale('fr')]),
        'fr',
      );
      expect(resolveLanguageCode(null, const [Locale('de')]), 'en');
      expect(resolveLanguageCode('xx', const []), 'en');
    });
  });
}
