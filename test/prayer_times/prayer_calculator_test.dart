import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/features/prayer_times/domain/prayer_calculator.dart';
import 'package:heures_de_priere/features/prayer_times/domain/prayer_settings.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Valeurs de référence obtenues auprès d'une implémentation indépendante
/// (API publique AlAdhan, algorithme PrayTimes), madhab standard.
/// On tolère ±2 minutes : les arrondis et les ajustements propres à chaque
/// méthode (ex. +1 min à Dhohr pour la LIM dans Adhan) diffèrent légèrement.
class _Reference {
  const _Reference(
    this.label,
    this.lat,
    this.lng,
    this.tzName,
    this.date,
    this.method,
    this.expected, {
    this.tolerance = const {},
  });

  final String label;
  final double lat;
  final double lng;
  final String tzName;
  final DateTime date;
  final CalculationMethodId method;
  final Map<PrayerName, String> expected;

  /// Tolérances particulières (minutes), sinon 2 minutes.
  final Map<PrayerName, int> tolerance;
}

final _references = <_Reference>[
  _Reference(
    'Paris (LIM, équinoxe)',
    48.8566,
    2.3522,
    'Europe/Paris',
    DateTime(2026, 3, 20),
    CalculationMethodId.mwl,
    const {
      PrayerName.fajr: '05:07',
      PrayerName.sunrise: '06:54',
      PrayerName.dhuhr: '12:58',
      PrayerName.asr: '16:17',
      PrayerName.maghrib: '19:03',
      PrayerName.isha: '20:44',
    },
  ),
  _Reference(
    'La Mecque (Umm al-Qura, été)',
    21.4225,
    39.8262,
    'Asia/Riyadh',
    DateTime(2026, 6, 15),
    CalculationMethodId.ummAlQura,
    const {
      PrayerName.fajr: '04:10',
      PrayerName.sunrise: '05:38',
      PrayerName.dhuhr: '12:21',
      PrayerName.asr: '15:41',
      PrayerName.maghrib: '19:04',
      PrayerName.isha: '20:34',
    },
  ),
  _Reference(
    'Jakarta (Singapour, hémisphère sud)',
    -6.2088,
    106.8456,
    'Asia/Jakarta',
    DateTime(2026, 1, 15),
    CalculationMethodId.singapore,
    const {
      PrayerName.fajr: '04:25',
      PrayerName.sunrise: '05:49',
      PrayerName.dhuhr: '12:02',
      PrayerName.asr: '15:27',
      PrayerName.maghrib: '18:15',
      PrayerName.isha: '19:30',
    },
  ),
  _Reference(
    'Oslo (LIM, hiver, haute latitude)',
    59.9139,
    10.7522,
    'Europe/Oslo',
    DateTime(2026, 1, 15),
    CalculationMethodId.mwl,
    const {
      PrayerName.fajr: '06:28',
      PrayerName.sunrise: '09:04',
      PrayerName.dhuhr: '12:26',
      PrayerName.asr: '13:33',
      PrayerName.maghrib: '15:50',
      PrayerName.isha: '18:18',
    },
    // En janvier à Oslo, le soleil ne monte qu'à ~9° : à l'heure de Asr il
    // se déplace très lentement en hauteur, et une infime différence de
    // déclinaison solaire entre algorithmes donne quelques minutes d'écart.
    tolerance: const {PrayerName.asr: 6},
  ),
  _Reference(
    'New York (ISNA, heure d\'été)',
    40.7128,
    -74.0060,
    'America/New_York',
    DateTime(2026, 7, 1),
    CalculationMethodId.isna,
    const {
      PrayerName.fajr: '03:50',
      PrayerName.sunrise: '05:29',
      PrayerName.dhuhr: '13:00',
      PrayerName.asr: '17:00',
      PrayerName.maghrib: '20:31',
      PrayerName.isha: '22:10',
    },
  ),
];

int _minutes(String hhmm) {
  final parts = hhmm.split(':').map(int.parse).toList();
  return parts[0] * 60 + parts[1];
}

void main() {
  // Avant toute déclaration de groupe : certains groupes calculent dès leur déclaration.
  tzdata.initializeTimeZones();

  const calculator = PrayerCalculator();

  DayPrayerTimes computeFor(
    _Reference r, {
    PrayerSettings? settings,
    DateTime? date,
  }) {
    final d = date ?? r.date;
    return calculator.compute(
      latitude: r.lat,
      longitude: r.lng,
      location: tz.getLocation(r.tzName),
      year: d.year,
      month: d.month,
      day: d.day,
      settings: settings ?? PrayerSettings(method: r.method),
    );
  }

  group('Horaires de référence', () {
    for (final r in _references) {
      test(r.label, () {
        final day = computeFor(r);
        for (final entry in r.expected.entries) {
          final t = day[entry.key];
          // Le jour civil local doit être respecté.
          expect(t.day, r.date.day, reason: '${entry.key} : mauvais jour');
          final diff = (t.hour * 60 + t.minute - _minutes(entry.value)).abs();
          expect(
            diff,
            lessThanOrEqualTo(r.tolerance[entry.key] ?? 2),
            reason:
                '${r.label} ${entry.key.name} : '
                '${t.hour}:${t.minute} au lieu de ${entry.value}',
          );
        }
      });
    }
  });

  test('Les horaires sont dans l\'ordre chronologique', () {
    for (final r in _references) {
      final day = computeFor(r);
      final times = PrayerName.values.map((p) => day[p]).toList();
      for (var i = 1; i < times.length; i++) {
        expect(times[i].isAfter(times[i - 1]), isTrue, reason: r.label);
      }
    }
  });

  test('Oslo en été (crépuscule permanent) : règle des hautes latitudes', () {
    final oslo = _references[3];
    for (final rule in HighLatitudeRuleId.values) {
      final day = computeFor(
        oslo,
        date: DateTime(2026, 6, 21),
        settings: PrayerSettings(highLatitudeRule: rule),
      );
      // Fajr doit exister et précéder le lever, Icha suivre le coucher.
      expect(day[PrayerName.fajr].isBefore(day[PrayerName.sunrise]), isTrue);
      expect(day[PrayerName.isha].isAfter(day[PrayerName.maghrib]), isTrue);
      // Icha ne dépasse jamais le Fajr suivant (égalité possible avec la
      // règle du milieu de la nuit).
      final nextFajr = day[PrayerName.fajr].add(const Duration(days: 1));
      expect(day[PrayerName.isha].isAfter(nextFajr), isFalse);
    }
  });

  test('Madhab hanafite : Asr plus tardif', () {
    final paris = _references[0];
    final standard = computeFor(paris);
    final hanafi = computeFor(
      paris,
      settings: const PrayerSettings(madhab: AsrMadhab.hanafi),
    );
    final delta = hanafi[PrayerName.asr].difference(standard[PrayerName.asr]);
    expect(delta.inMinutes, inInclusiveRange(30, 120));
    // Référence AlAdhan (école hanafite) : 17:08.
    final t = hanafi[PrayerName.asr];
    expect((t.hour * 60 + t.minute - _minutes('17:08')).abs(), lessThan(3));
  });

  test('Ajustements manuels en minutes', () {
    final paris = _references[0];
    final base = computeFor(paris);
    final adjusted = computeFor(
      paris,
      settings: const PrayerSettings(
        adjustments: {PrayerName.fajr: -5, PrayerName.isha: 10},
      ),
    );
    expect(
      adjusted[PrayerName.fajr].difference(base[PrayerName.fajr]).inMinutes,
      -5,
    );
    expect(
      adjusted[PrayerName.isha].difference(base[PrayerName.isha]).inMinutes,
      10,
    );
    expect(adjusted[PrayerName.dhuhr], base[PrayerName.dhuhr]);
  });

  test('UOIF (12°) : Fajr plus tardif et Icha plus tôt que la LIM', () {
    final paris = _references[0];
    final mwl = computeFor(paris);
    final uoif = computeFor(
      paris,
      settings: const PrayerSettings(method: CalculationMethodId.uoif),
    );
    expect(uoif[PrayerName.fajr].isAfter(mwl[PrayerName.fajr]), isTrue);
    expect(uoif[PrayerName.isha].isBefore(mwl[PrayerName.isha]), isTrue);
  });

  test('Méthode personnalisée = mêmes angles que la LIM', () {
    final paris = _references[0];
    final custom = computeFor(
      paris,
      settings: const PrayerSettings(
        method: CalculationMethodId.custom,
        customFajrAngle: 18,
        customIshaAngle: 17,
      ),
    );
    final mwl = computeFor(paris);
    expect(custom[PrayerName.fajr], mwl[PrayerName.fajr]);
    expect(custom[PrayerName.isha], mwl[PrayerName.isha]);
  });

  test('Umm al-Qura : Icha 120 min après Maghrib pendant le Ramadan', () {
    final mecca = _references[1];
    // 1er mars 2026 = Ramadan 1447.
    final day = computeFor(mecca, date: DateTime(2026, 3, 1));
    final gap = day[PrayerName.isha].difference(day[PrayerName.maghrib]);
    expect(gap.inMinutes, 120);
  });

  test('Changement d\'heure : Paris passe à l\'heure d\'été le 29/03/2026', () {
    final paris = _references[0];
    final before = computeFor(paris, date: DateTime(2026, 3, 28));
    final after = computeFor(paris, date: DateTime(2026, 3, 29));
    expect(before[PrayerName.dhuhr].timeZoneOffset, const Duration(hours: 1));
    expect(after[PrayerName.dhuhr].timeZoneOffset, const Duration(hours: 2));
    // Dhohr « saute » d'environ une heure sur l'horloge locale.
    final b = before[PrayerName.dhuhr];
    final a = after[PrayerName.dhuhr];
    expect(
      (a.hour * 60 + a.minute) - (b.hour * 60 + b.minute),
      inInclusiveRange(59, 60),
    );
  });

  group('Prochaine prière', () {
    final paris = _references[0];
    final today = computeFor(paris);
    final tomorrow = computeFor(paris, date: DateTime(2026, 3, 21));
    final location = tz.getLocation('Europe/Paris');

    test('avant Fajr : Icha de la veille en cours, Fajr à venir', () {
      final now = tz.TZDateTime(location, 2026, 3, 20, 3);
      final m = prayerMomentAt(now, today, tomorrow);
      expect(m.current, PrayerName.isha);
      expect(m.next, PrayerName.fajr);
      expect(m.nextTime, today[PrayerName.fajr]);
    });

    test('après Shourouq : aucune prière en cours, Dhohr à venir', () {
      final now = tz.TZDateTime(location, 2026, 3, 20, 9);
      final m = prayerMomentAt(now, today, tomorrow);
      expect(m.current, isNull);
      expect(m.next, PrayerName.dhuhr);
    });

    test('après Icha : Fajr du lendemain', () {
      final now = tz.TZDateTime(location, 2026, 3, 20, 23);
      final m = prayerMomentAt(now, today, tomorrow);
      expect(m.current, PrayerName.isha);
      expect(m.next, PrayerName.fajr);
      expect(m.nextTime, tomorrow[PrayerName.fajr]);
      expect(m.remaining(now).inHours, inInclusiveRange(5, 7));
    });
  });

  group('Méthode recommandée par pays', () {
    test('exemples', () {
      expect(recommendedMethodForCountry('SA'), CalculationMethodId.ummAlQura);
      expect(recommendedMethodForCountry('fr'), CalculationMethodId.uoif);
      expect(recommendedMethodForCountry('TR'), CalculationMethodId.diyanet);
      expect(recommendedMethodForCountry('US'), CalculationMethodId.isna);
      expect(recommendedMethodForCountry('EG'), CalculationMethodId.egypt);
      expect(recommendedMethodForCountry('ID'), CalculationMethodId.singapore);
      expect(recommendedMethodForCountry('XX'), CalculationMethodId.mwl);
      expect(recommendedMethodForCountry(null), CalculationMethodId.mwl);
    });
  });

  test('Sérialisation des réglages', () {
    const s = PrayerSettings(
      method: CalculationMethodId.custom,
      methodChosenByUser: true,
      madhab: AsrMadhab.hanafi,
      highLatitudeRule: HighLatitudeRuleId.twilightAngle,
      adjustments: {PrayerName.maghrib: 3},
      customFajrAngle: 15.5,
      customIshaAngle: 14,
      hijriAdjustment: -1,
    );
    final back = PrayerSettings.fromJson(s.toJson());
    expect(back.toJson(), s.toJson());
  });
}
