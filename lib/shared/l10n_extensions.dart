import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../features/prayer_times/domain/prayer_settings.dart';
import '../features/qibla/domain/compass_math.dart';
import '../l10n/generated/app_localizations.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Code de langue de l'interface : fr, ar ou en.
  String get languageCode => Localizations.localeOf(this).languageCode;
}

extension PrayerNameL10n on PrayerName {
  String label(AppLocalizations l) => switch (this) {
    PrayerName.fajr => l.prayerFajr,
    PrayerName.sunrise => l.prayerSunrise,
    PrayerName.dhuhr => l.prayerDhuhr,
    PrayerName.asr => l.prayerAsr,
    PrayerName.maghrib => l.prayerMaghrib,
    PrayerName.isha => l.prayerIsha,
  };
}

extension CalculationMethodL10n on CalculationMethodId {
  String label(AppLocalizations l) => switch (this) {
    CalculationMethodId.mwl => l.methodMwl,
    CalculationMethodId.isna => l.methodIsna,
    CalculationMethodId.egypt => l.methodEgypt,
    CalculationMethodId.ummAlQura => l.methodUmmAlQura,
    CalculationMethodId.karachi => l.methodKarachi,
    CalculationMethodId.uoif => l.methodUoif,
    CalculationMethodId.diyanet => l.methodDiyanet,
    CalculationMethodId.gulf => l.methodGulf,
    CalculationMethodId.kuwait => l.methodKuwait,
    CalculationMethodId.qatar => l.methodQatar,
    CalculationMethodId.singapore => l.methodSingapore,
    CalculationMethodId.moonsighting => l.methodMoonsighting,
    CalculationMethodId.custom => l.methodCustom,
  };
}

extension HighLatitudeL10n on HighLatitudeRuleId {
  String label(AppLocalizations l) => switch (this) {
    HighLatitudeRuleId.auto => l.highLatitudeAuto,
    HighLatitudeRuleId.middleOfTheNight => l.highLatitudeMiddle,
    HighLatitudeRuleId.seventhOfTheNight => l.highLatitudeSeventh,
    HighLatitudeRuleId.twilightAngle => l.highLatitudeAngle,
  };
}

extension CompassAccuracyL10n on CompassAccuracy {
  String label(AppLocalizations l) => switch (this) {
    CompassAccuracy.high => l.accuracyHigh,
    CompassAccuracy.medium => l.accuracyMedium,
    CompassAccuracy.low => l.accuracyLow,
    CompassAccuracy.unreliable => l.accuracyUnreliable,
    CompassAccuracy.unknown => l.accuracyUnknown,
  };
}

/// Formatage des heures et nombres selon la langue.
abstract final class Formats {
  /// Heure sur 24 h (ex. 05:07). En arabe, chiffres arabes orientaux.
  static String time(DateTime t, String languageCode) =>
      DateFormat.Hm(languageCode).format(t);

  static String number(num n, String languageCode, {int decimals = 0}) {
    final f = NumberFormat.decimalPattern(languageCode)
      ..minimumFractionDigits = decimals
      ..maximumFractionDigits = decimals;
    return f.format(n);
  }

  /// Compte à rebours HH:MM:SS.
  static String countdown(Duration d, String languageCode) {
    final total = d.isNegative ? 0 : d.inSeconds;
    String two(int v) =>
        Formats.number(v, languageCode).padLeft(2, _zero(languageCode));
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    return '${two(h)}:${two(m)}:${two(s)}';
  }

  static String _zero(String languageCode) =>
      NumberFormat.decimalPattern(languageCode).format(0);

  /// Date longue (ex. « vendredi 20 mars 2026 »).
  static String longDate(DateTime d, String languageCode) =>
      DateFormat.yMMMMEEEEd(languageCode).format(d);
}
