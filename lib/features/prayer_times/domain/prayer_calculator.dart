import 'package:adhan/adhan.dart' as adhan;
import 'package:timezone/timezone.dart' as tz;

import 'hijri_date.dart';
import 'prayer_settings.dart';

/// Horaires d'une journée, exprimés dans le fuseau horaire du lieu.
class DayPrayerTimes {
  const DayPrayerTimes({required this.date, required this.times});

  /// Jour civil local (année, mois, jour ; l'heure est ignorée).
  final DateTime date;
  final Map<PrayerName, tz.TZDateTime> times;

  tz.TZDateTime operator [](PrayerName p) => times[p]!;
}

/// Calcul 100 % local des heures de prière (bibliothèque Adhan).
class PrayerCalculator {
  const PrayerCalculator();

  /// Paramètres Adhan correspondant aux réglages.
  ///
  /// [latitude] est conservée pour d'éventuelles règles dépendant du lieu ;
  /// [isRamadan] ajoute 30 min à Icha pour Umm al-Qura et Qatar (intervalle
  /// fixe après le Maghrib porté à 120 min pendant le Ramadan).
  adhan.CalculationParameters parametersFor(
    PrayerSettings s, {
    required double latitude,
    bool isRamadan = false,
  }) {
    final params = switch (s.method) {
      CalculationMethodId.mwl =>
        adhan.CalculationMethod.muslim_world_league.getParameters(),
      CalculationMethodId.isna =>
        adhan.CalculationMethod.north_america.getParameters(),
      CalculationMethodId.egypt =>
        adhan.CalculationMethod.egyptian.getParameters(),
      CalculationMethodId.ummAlQura =>
        adhan.CalculationMethod.umm_al_qura.getParameters(),
      CalculationMethodId.karachi =>
        adhan.CalculationMethod.karachi.getParameters(),
      CalculationMethodId.diyanet =>
        adhan.CalculationMethod.turkey.getParameters(),
      CalculationMethodId.gulf => adhan.CalculationMethod.dubai.getParameters(),
      CalculationMethodId.kuwait =>
        adhan.CalculationMethod.kuwait.getParameters(),
      CalculationMethodId.qatar =>
        adhan.CalculationMethod.qatar.getParameters(),
      CalculationMethodId.singapore =>
        adhan.CalculationMethod.singapore.getParameters(),
      CalculationMethodId.moonsighting =>
        adhan.CalculationMethod.moon_sighting_committee.getParameters(),
      // UOIF : 12° pour Fajr et Icha.
      CalculationMethodId.uoif => adhan.CalculationParameters(
        fajrAngle: 12,
        ishaAngle: 12,
      ),
      CalculationMethodId.custom => adhan.CalculationParameters(
        fajrAngle: s.customFajrAngle,
        ishaAngle: s.customIshaAngle,
      ),
    };

    params.madhab = s.madhab == AsrMadhab.hanafi
        ? adhan.Madhab.hanafi
        : adhan.Madhab.shafi;

    params.highLatitudeRule = switch (s.highLatitudeRule) {
      HighLatitudeRuleId.middleOfTheNight =>
        adhan.HighLatitudeRule.middle_of_the_night,
      HighLatitudeRuleId.seventhOfTheNight =>
        adhan.HighLatitudeRule.seventh_of_the_night,
      // La règle « angle » exige un angle d'Icha (pas d'intervalle fixe).
      HighLatitudeRuleId.twilightAngle =>
        params.ishaAngle == null || params.ishaInterval > 0
            ? adhan.HighLatitudeRule.seventh_of_the_night
            : adhan.HighLatitudeRule.twilight_angle,
      // Automatique : la règle « angle » ne modifie Fajr/Icha que lorsque le
      // crépuscule astronomique dure trop longtemps (été en Europe du Nord),
      // sans décaler les horaires le reste de l'année.
      HighLatitudeRuleId.auto =>
        params.ishaAngle == null || params.ishaInterval > 0
            ? adhan.HighLatitudeRule.middle_of_the_night
            : adhan.HighLatitudeRule.twilight_angle,
    };

    if (isRamadan && params.ishaInterval > 0) {
      params.ishaInterval += 30;
    }

    params.adjustments = adhan.PrayerAdjustments(
      fajr: s.adjustmentFor(PrayerName.fajr),
      sunrise: s.adjustmentFor(PrayerName.sunrise),
      dhuhr: s.adjustmentFor(PrayerName.dhuhr),
      asr: s.adjustmentFor(PrayerName.asr),
      maghrib: s.adjustmentFor(PrayerName.maghrib),
      isha: s.adjustmentFor(PrayerName.isha),
    );
    return params;
  }

  /// Horaires du jour civil [year]-[month]-[day] au lieu donné.
  ///
  /// Adhan renvoie des instants UTC ; on les convertit dans le fuseau IANA du
  /// lieu (et non celui du téléphone), ce qui gère correctement l'heure d'été,
  /// y compris pour une ville favorite située dans un autre pays.
  DayPrayerTimes compute({
    required double latitude,
    required double longitude,
    required tz.Location location,
    required int year,
    required int month,
    required int day,
    required PrayerSettings settings,
  }) {
    final hijri = HijriDate.fromGregorian(
      DateTime(year, month, day),
      adjustmentDays: settings.hijriAdjustment,
    );
    final params = parametersFor(
      settings,
      latitude: latitude,
      isRamadan: hijri.month == 9,
    );
    final pt = adhan.PrayerTimes.utc(
      adhan.Coordinates(latitude, longitude),
      adhan.DateComponents(year, month, day),
      params,
    );
    tz.TZDateTime local(DateTime utc) => tz.TZDateTime.from(utc, location);
    return DayPrayerTimes(
      date: DateTime(year, month, day),
      times: {
        PrayerName.fajr: local(pt.fajr),
        PrayerName.sunrise: local(pt.sunrise),
        PrayerName.dhuhr: local(pt.dhuhr),
        PrayerName.asr: local(pt.asr),
        PrayerName.maghrib: local(pt.maghrib),
        PrayerName.isha: local(pt.isha),
      },
    );
  }
}

/// Situation à un instant donné : prière en cours et prochaine prière.
class PrayerMoment {
  const PrayerMoment({
    required this.current,
    required this.next,
    required this.nextTime,
  });

  /// Prière dont le temps est en cours, ou null (entre Shourouq et Dhohr).
  final PrayerName? current;

  /// Prochaine prière (Shourouq exclu).
  final PrayerName next;
  final tz.TZDateTime nextTime;

  Duration remaining(DateTime now) => nextTime.difference(now);
}

/// Détermine la prière en cours et la prochaine.
///
/// [today] et [tomorrow] sont les horaires du jour local et du lendemain.
PrayerMoment prayerMomentAt(
  DateTime now,
  DayPrayerTimes today,
  DayPrayerTimes tomorrow,
) {
  PrayerName? current;
  if (!now.isBefore(today[PrayerName.isha])) {
    current = PrayerName.isha;
  } else if (!now.isBefore(today[PrayerName.maghrib])) {
    current = PrayerName.maghrib;
  } else if (!now.isBefore(today[PrayerName.asr])) {
    current = PrayerName.asr;
  } else if (!now.isBefore(today[PrayerName.dhuhr])) {
    current = PrayerName.dhuhr;
  } else if (!now.isBefore(today[PrayerName.sunrise])) {
    current = null; // le temps de Fajr est terminé
  } else if (!now.isBefore(today[PrayerName.fajr])) {
    current = PrayerName.fajr;
  } else {
    current = PrayerName.isha; // Icha de la veille, jusqu'à Fajr
  }

  for (final p in PrayerName.values.where((p) => p.isPrayer)) {
    if (today[p].isAfter(now)) {
      return PrayerMoment(current: current, next: p, nextTime: today[p]);
    }
  }
  return PrayerMoment(
    current: current,
    next: PrayerName.fajr,
    nextTime: tomorrow[PrayerName.fajr],
  );
}
