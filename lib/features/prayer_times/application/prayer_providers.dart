import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/storage/key_value_store.dart';
import '../../location/application/location_controller.dart';
import '../../location/domain/place.dart';
import '../domain/hijri_date.dart';
import '../domain/prayer_calculator.dart';
import '../domain/prayer_settings.dart';

/// Réglages de calcul enregistrés par l'utilisateur.
class PrayerSettingsController extends Notifier<PrayerSettings> {
  static const storageKey = 'prayer_settings';

  @override
  PrayerSettings build() {
    final json = ref.read(keyValueStoreProvider).getJson(storageKey);
    return json == null
        ? const PrayerSettings()
        : PrayerSettings.fromJson(json);
  }

  Future<void> update(PrayerSettings Function(PrayerSettings) change) async {
    state = change(state);
    await ref.read(keyValueStoreProvider).setJson(storageKey, state.toJson());
  }

  /// Choix explicite d'une méthode ; `null` = revenir au choix automatique.
  Future<void> setMethod(CalculationMethodId? method) => update(
    (s) => method == null
        ? s.copyWith(methodChosenByUser: false)
        : s.copyWith(method: method, methodChosenByUser: true),
  );

  Future<void> setAdjustment(PrayerName prayer, int minutes) => update(
    (s) => s.copyWith(adjustments: {...s.adjustments, prayer: minutes}),
  );
}

final prayerSettingsProvider =
    NotifierProvider<PrayerSettingsController, PrayerSettings>(
      PrayerSettingsController.new,
    );

/// Réglages réellement utilisés : tant que l'utilisateur n'a pas choisi,
/// la méthode suit le pays du lieu courant.
final effectivePrayerSettingsProvider = Provider<PrayerSettings>((ref) {
  final settings = ref.watch(prayerSettingsProvider);
  if (settings.methodChosenByUser) return settings;
  final country = ref.watch(currentPlaceProvider)?.countryCode;
  return settings.copyWith(method: recommendedMethodForCountry(country));
});

/// Horloge : émet l'heure courante chaque seconde (compte à rebours).
final clockProvider = StreamProvider<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  controller.add(DateTime.now());
  final timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => controller.add(DateTime.now()),
  );
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

/// Fuseau horaire IANA du lieu courant.
tz.Location placeLocation(Place place) {
  try {
    return tz.getLocation(place.timeZone);
  } on tz.LocationNotFoundException {
    return tz.UTC;
  }
}

/// Clé d'un jour civil (sans heure).
typedef DayKey = ({int year, int month, int day});

DayKey dayKeyOf(DateTime d) => (year: d.year, month: d.month, day: d.day);

/// Horaires d'un jour civil au lieu courant (null sans lieu).
final dayPrayerTimesProvider = Provider.family<DayPrayerTimes?, DayKey>((
  ref,
  day,
) {
  final place = ref.watch(currentPlaceProvider);
  if (place == null) return null;
  final settings = ref.watch(effectivePrayerSettingsProvider);
  return const PrayerCalculator().compute(
    latitude: place.latitude,
    longitude: place.longitude,
    location: placeLocation(place),
    year: day.year,
    month: day.month,
    day: day.day,
    settings: settings,
  );
});

/// Données de l'écran principal, recalculées à chaque seconde.
class PrayerDashboard {
  const PrayerDashboard({
    required this.place,
    required this.now,
    required this.today,
    required this.moment,
    required this.hijri,
  });

  final Place place;

  /// Heure actuelle dans le fuseau du lieu.
  final tz.TZDateTime now;
  final DayPrayerTimes today;
  final PrayerMoment moment;
  final HijriDate hijri;
}

final prayerDashboardProvider = Provider<PrayerDashboard?>((ref) {
  final place = ref.watch(currentPlaceProvider);
  if (place == null) return null;
  final clock = ref.watch(clockProvider).value ?? DateTime.now();
  final now = tz.TZDateTime.from(clock, placeLocation(place));
  final todayKey = dayKeyOf(now);
  final tomorrowDate = DateTime(now.year, now.month, now.day + 1);
  final today = ref.watch(dayPrayerTimesProvider(todayKey));
  final tomorrow = ref.watch(dayPrayerTimesProvider(dayKeyOf(tomorrowDate)));
  if (today == null || tomorrow == null) return null;
  final settings = ref.watch(effectivePrayerSettingsProvider);
  return PrayerDashboard(
    place: place,
    now: now,
    today: today,
    moment: prayerMomentAt(now, today, tomorrow),
    hijri: HijriDate.fromGregorian(
      DateTime(now.year, now.month, now.day),
      adjustmentDays: settings.hijriAdjustment,
    ),
  );
});
