/// Traitement du signal de la boussole (pur Dart, testable).
library;

import 'dart:math' as math;

import 'package:geomag/geomag.dart';

import '../../../shared/utils/geo_math.dart';

/// Filtre passe-bas circulaire pour un cap en degrés.
///
/// On lisse séparément le sinus et le cosinus : ainsi le passage 359° → 0°
/// ne provoque pas de saut (un lissage direct des degrés ferait tourner
/// l'aiguille de 360°).
class HeadingSmoother {
  HeadingSmoother({this.alpha = 0.15}) : assert(alpha > 0 && alpha <= 1);

  /// Part de la nouvelle mesure (0 < alpha ≤ 1). Plus petit = plus lisse.
  final double alpha;
  double? _sin;
  double? _cos;

  double? get value => _sin == null
      ? null
      : normalizeDegrees(radToDeg(math.atan2(_sin!, _cos!)));

  double add(double headingDegrees) {
    final r = degToRad(headingDegrees);
    if (_sin == null) {
      _sin = math.sin(r);
      _cos = math.cos(r);
    } else {
      _sin = _sin! + alpha * (math.sin(r) - _sin!);
      _cos = _cos! + alpha * (math.cos(r) - _cos!);
    }
    return value!;
  }

  void reset() {
    _sin = null;
    _cos = null;
  }
}

/// Déclinaison magnétique (degrés, positive vers l'est) selon le modèle
/// mondial WMM-2025 (NOAA / BGS), calculée localement.
double magneticDeclination(double latitude, double longitude, DateTime date) =>
    GeoMag().calculate(latitude, longitude, 0, date).dec;

/// Cap géographique à partir du cap magnétique :
/// nord vrai = nord magnétique + déclinaison.
double trueHeadingFromMagnetic(double magneticHeading, double declination) =>
    normalizeDegrees(magneticHeading + declination);

/// Précision estimée du capteur.
enum CompassAccuracy { high, medium, low, unreliable, unknown }

/// Intensité normale du champ terrestre : environ 22 à 67 µT selon le lieu.
/// En dehors de cette plage, un objet métallique ou magnétique perturbe la mesure.
bool isMagneticInterference(double? fieldMicroTesla) =>
    fieldMicroTesla != null && (fieldMicroTesla < 20 || fieldMicroTesla > 70);

/// Convertit la précision Android (SensorManager.SENSOR_STATUS_*).
CompassAccuracy accuracyFromAndroidStatus(int? status) => switch (status) {
  3 => CompassAccuracy.high,
  2 => CompassAccuracy.medium,
  1 => CompassAccuracy.low,
  0 => CompassAccuracy.unreliable,
  _ => CompassAccuracy.unknown,
};

/// Convertit la précision iOS (CLHeading.headingAccuracy, en degrés ; < 0 = invalide).
CompassAccuracy accuracyFromDegrees(double? degrees) {
  if (degrees == null) return CompassAccuracy.unknown;
  if (degrees < 0) return CompassAccuracy.unreliable;
  if (degrees <= 15) return CompassAccuracy.high;
  if (degrees <= 30) return CompassAccuracy.medium;
  return CompassAccuracy.low;
}

/// Seuils d'alignement sur la Qibla (en degrés). L'hystérésis évite que
/// l'indicateur vert et la vibration clignotent à la limite.
const double alignEnterThreshold = 3;
const double alignExitThreshold = 4.5;

bool computeAligned({required double deltaDegrees, required bool wasAligned}) {
  final d = deltaDegrees.abs();
  return wasAligned ? d <= alignExitThreshold : d <= alignEnterThreshold;
}
