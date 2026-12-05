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

/// Version du format lu par les widgets natifs (Android et iOS).
const widgetSnapshotVersion = 1;

/// Nombre de jours d'avance : le widget reste juste une semaine sans que
/// l'application soit ouverte.
const widgetDays = 7;

/// Les cinq prières affichées par le widget (sans le lever du soleil).
const widgetPrayers = [
  PrayerName.fajr,
  PrayerName.dhuhr,
  PrayerName.asr,
  PrayerName.maghrib,
  PrayerName.isha,
];

/// Données du widget d'écran d'accueil, en JSON.
///
/// Le widget natif ne calcule rien : il reçoit les instants (millisecondes
/// depuis 1970) et les heures déjà formatées dans la langue et le fuseau du
/// lieu, puis choisit lui-même la prochaine prière selon l'heure courante.
/// Format :
/// ```json
/// {
///   "v": 1, "lang": "fr", "rtl": false, "place": "Paris",
///   "nextLabel": "Prochaine prière", "staleLabel": "...",
///   "prayers": ["Fajr", "Dhohr", "Asr", "Maghrib", "Icha"],
///   "days": [{"date": "2026-03-15", "times": [1773...], "text": ["06:01", ...]}]
/// }
/// ```
Map<String, Object?> buildWidgetSnapshot({
  required Place place,
  required PrayerSettings settings,
  required String languageCode,
  required DateTime now,
}) {
  final lang = languageCode;
  final l = lookupAppLocalizations(Locale(lang));
  final location = placeLocation(place);
  final localNow = tz.TZDateTime.from(now, location);
  const calculator = PrayerCalculator();
  final timeFormat = DateFormat.Hm(lang);

  return {
    'v': widgetSnapshotVersion,
    'lang': lang,
    'rtl': lang == 'ar',
    'place': place.localizedName(lang),
    'nextLabel': l.widgetNextPrayer,
    'staleLabel': l.widgetStale,
    'prayers': [for (final p in widgetPrayers) p.label(l)],
    'days': [
      for (var i = 0; i < widgetDays; i++)
        if (DateTime(localNow.year, localNow.month, localNow.day + i)
            case final d)
          () {
            final times = calculator.compute(
              latitude: place.latitude,
              longitude: place.longitude,
              location: location,
              year: d.year,
              month: d.month,
              day: d.day,
              settings: settings,
            );
            return {
              'date': DateFormat('yyyy-MM-dd').format(d),
              'times': [
                for (final p in widgetPrayers) times[p].millisecondsSinceEpoch,
              ],
              'text': [
                for (final p in widgetPrayers) timeFormat.format(times[p]),
              ],
            };
          }(),
    ],
  };
}

/// Instants où le widget doit se redessiner : chaque prière à venir.
List<DateTime> widgetUpdateTimes(Map<String, Object?> snapshot, DateTime now) {
  final result = <DateTime>[];
  for (final d in snapshot['days']! as List<Object?>) {
    for (final t in (d! as Map<String, Object?>)['times']! as List<Object?>) {
      final when = DateTime.fromMillisecondsSinceEpoch(t! as int);
      if (when.isAfter(now)) result.add(when);
    }
  }
  return result;
}
