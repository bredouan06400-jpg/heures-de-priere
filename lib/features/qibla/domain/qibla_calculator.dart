import '../../../shared/utils/geo_math.dart';

/// Coordonnées de la Kaaba (Masjid al-Haram, La Mecque).
const double kaabaLatitude = 21.422487;
const double kaabaLongitude = 39.826206;

/// Direction et distance de la Qibla depuis un point.
class QiblaInfo {
  const QiblaInfo({required this.bearing, required this.distanceKm});

  /// Relèvement initial du grand cercle vers la Kaaba, en degrés depuis le
  /// nord géographique (sens horaire).
  final double bearing;
  final double distanceKm;
}

/// Calcule la direction de la Qibla par le grand cercle (orthodromie) : c'est
/// la direction du plus court chemin à la surface de la Terre, celle retenue
/// par la grande majorité des savants contemporains.
QiblaInfo computeQibla(double latitude, double longitude) => QiblaInfo(
  bearing: initialBearingDegrees(
    latitude,
    longitude,
    kaabaLatitude,
    kaabaLongitude,
  ),
  distanceKm: haversineDistanceKm(
    latitude,
    longitude,
    kaabaLatitude,
    kaabaLongitude,
  ),
);
