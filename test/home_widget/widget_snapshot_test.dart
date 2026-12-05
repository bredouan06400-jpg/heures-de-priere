import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/features/home_widget/application/home_widget_sync.dart';
import 'package:heures_de_priere/features/home_widget/domain/widget_snapshot.dart';
import 'package:heures_de_priere/features/location/domain/place.dart';
import 'package:heures_de_priere/features/prayer_times/domain/prayer_settings.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import '../helpers/fake_home_widget.dart';

const _makkah = Place(
  id: 104515,
  name: 'Mecca',
  nameFr: 'La Mecque',
  nameAr: 'مكة المكرمة',
  countryCode: 'SA',
  latitude: 21.4225,
  longitude: 39.8262,
  timeZone: 'Asia/Riyadh',
);

const _settings = PrayerSettings(method: CalculationMethodId.ummAlQura);

void main() {
  setUpAll(() async {
    tzdata.initializeTimeZones();
    await initializeDateFormatting();
  });

  // 10 h UTC = 13 h à La Mecque : Fajr et Dhohr sont passés.
  final now = DateTime.utc(2026, 3, 15, 10);

  Map<String, Object?> snapshot(String lang) => buildWidgetSnapshot(
    place: _makkah,
    settings: _settings,
    languageCode: lang,
    now: now,
  );

  test('une semaine, cinq prières par jour, dans l\'ordre', () {
    final s = snapshot('fr');
    expect(s['v'], widgetSnapshotVersion);
    expect(s['place'], 'La Mecque');
    expect(s['prayers'], ['Fajr', 'Dhohr', 'Asr', 'Maghrib', 'Icha']);
    final days = s['days']! as List<Object?>;
    expect(days, hasLength(widgetDays));
    expect((days.first! as Map<String, Object?>)['date'], '2026-03-15');
    var previous = 0;
    for (final d in days) {
      final day = d! as Map<String, Object?>;
      final times = (day['times']! as List<Object?>).cast<int>();
      expect(times, hasLength(5));
      expect(day['text']! as List<Object?>, hasLength(5));
      for (final t in times) {
        expect(t, greaterThan(previous));
        previous = t;
      }
    }
    // Le JSON passe tel quel au code natif.
    expect(jsonDecode(jsonEncode(s)), isA<Map<String, Object?>>());
  });

  test('heures formatées dans le fuseau du lieu', () {
    final day =
        (snapshot('fr')['days']! as List<Object?>).first!
            as Map<String, Object?>;
    final dhuhr = (day['text']! as List<Object?>)[1]! as String;
    // Dhohr à La Mecque, vers 12 h 30 heure locale (UTC+3).
    expect(dhuhr, startsWith('12:'));
  });

  test('arabe : sens de droite à gauche et libellés arabes', () {
    final s = snapshot('ar');
    expect(s['rtl'], isTrue);
    expect(s['place'], 'مكة المكرمة');
    expect((s['prayers']! as List<Object?>).first, 'الفجر');
  });

  test('mises à jour programmées aux prochaines prières seulement', () {
    final times = widgetUpdateTimes(snapshot('en'), now);
    // Aujourd'hui : Asr, Maghrib, Icha ; puis 6 jours complets.
    expect(times, hasLength(3 + 6 * 5));
    expect(times.every((t) => t.isAfter(now)), isTrue);
  });

  test('synchronisation : publication, puis effacement sans lieu', () async {
    final fake = FakeHomeWidget();
    final sync = HomeWidgetSync(fake);
    await sync.sync(const WidgetInput(_makkah, _settings, 'fr'));
    expect(fake.snapshot?['place'], 'La Mecque');
    expect(fake.updateTimes, isNotEmpty);
    await sync.sync(const WidgetInput(null, _settings, 'fr'));
    expect(fake.snapshot, isNull);
    expect(fake.clearCount, 1);
  });
}
