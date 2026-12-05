import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/features/location/domain/place.dart';
import 'package:heures_de_priere/features/prayer_times/application/calendar_pdf.dart';
import 'package:heures_de_priere/features/prayer_times/domain/month_timetable.dart';
import 'package:heures_de_priere/features/prayer_times/domain/prayer_settings.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

/// Lecture des polices depuis le disque (sans moteur Flutter).
Future<ByteData> loadFontFromDisk(String path) async =>
    ByteData.sublistView(File(path).readAsBytesSync());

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

void main() {
  late CalendarPdfFonts fonts;

  setUpAll(() async {
    tzdata.initializeTimeZones();
    await initializeDateFormatting();
    fonts = await CalendarPdfFonts.load(loadFontFromDisk);
  });

  MonthTimetable march() => buildMonthTimetable(
    place: _paris,
    year: 2026,
    month: 3,
    settings: const PrayerSettings(method: CalculationMethodId.uoif),
  );

  test('un mois complet, heure d\'été comprise', () {
    final t = march();
    expect(t.rows, hasLength(31));
    // Passage à l'heure d'été le 29 mars 2026 : Dhohr avance d'environ 1 h.
    final before = t.rows[27].times[PrayerName.dhuhr];
    final after = t.rows[28].times[PrayerName.dhuhr];
    expect(after.hour - before.hour, 1);
    // Le 1er Ramadan 1447 tombe le 18 février 2026 : mars commence en Ramadan.
    expect(t.rows.first.hijri.month, 9);
  });

  test('nom de fichier lisible et sans caractères spéciaux', () {
    expect(calendarPdfFileName(march()), 'horaires-paris-2026-03.pdf');
  });

  for (final lang in ['fr', 'en', 'ar']) {
    test('PDF en $lang', () async {
      final bytes = await buildCalendarPdf(
        march(),
        languageCode: lang,
        fonts: fonts,
        generatedAt: DateTime(2026, 3, 1),
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      // Polices réduites aux caractères utilisés : fichier léger.
      expect(bytes.length, lessThan(300 * 1024));
      final out = Platform.environment['PDF_SAMPLE_DIR'];
      if (out != null) {
        File('$out/calendrier-$lang.pdf').writeAsBytesSync(bytes);
      }
    });
  }
}
