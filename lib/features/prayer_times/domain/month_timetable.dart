import '../../location/domain/place.dart';
import '../application/prayer_providers.dart' show placeLocation;
import 'hijri_date.dart';
import 'prayer_calculator.dart';
import 'prayer_settings.dart';

/// Une ligne du calendrier mensuel.
class TimetableRow {
  const TimetableRow({
    required this.date,
    required this.hijri,
    required this.times,
  });

  final DateTime date;
  final HijriDate hijri;
  final DayPrayerTimes times;
}

/// Horaires d'un mois entier pour un lieu (écran et export PDF).
class MonthTimetable {
  const MonthTimetable({
    required this.place,
    required this.year,
    required this.month,
    required this.settings,
    required this.rows,
  });

  final Place place;
  final int year;
  final int month;

  /// Réglages effectifs (méthode automatique déjà résolue).
  final PrayerSettings settings;
  final List<TimetableRow> rows;
}

/// Calcule tous les jours du mois, dans le fuseau du lieu.
MonthTimetable buildMonthTimetable({
  required Place place,
  required int year,
  required int month,
  required PrayerSettings settings,
}) {
  const calculator = PrayerCalculator();
  final location = placeLocation(place);
  final days = DateTime(year, month + 1, 0).day;
  return MonthTimetable(
    place: place,
    year: year,
    month: month,
    settings: settings,
    rows: [
      for (var d = 1; d <= days; d++)
        TimetableRow(
          date: DateTime(year, month, d),
          hijri: HijriDate.fromGregorian(
            DateTime(year, month, d),
            adjustmentDays: settings.hijriAdjustment,
          ),
          times: calculator.compute(
            latitude: place.latitude,
            longitude: place.longitude,
            location: location,
            year: year,
            month: month,
            day: d,
            settings: settings,
          ),
        ),
    ],
  );
}
