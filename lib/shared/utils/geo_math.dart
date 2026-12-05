/// Outils de géométrie sphérique (distances, relèvements, angles).
library;

import 'dart:math' as math;

/// Rayon moyen de la Terre en kilomètres (IUGG).
const double earthRadiusKm = 6371.0088;

double degToRad(double deg) => deg * math.pi / 180;
double radToDeg(double rad) => rad * 180 / math.pi;

/// Ramène un angle dans l'intervalle [0, 360[.
double normalizeDegrees(double deg) {
  final r = deg % 360;
  return r < 0 ? r + 360 : r;
}

/// Plus petite différence signée `to - from`, dans ]-180, 180].
/// Positif : il faut tourner dans le sens horaire.
double signedAngleDifference(double from, double to) {
  var d = normalizeDegrees(to - from);
  if (d > 180) d -= 360;
  return d;
}

/// Distance du grand cercle (formule de haversine), en kilomètres.
double haversineDistanceKm(double lat1, double lng1, double lat2, double lng2) {
  final dLat = degToRad(lat2 - lat1);
  final dLng = degToRad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(degToRad(lat1)) *
          math.cos(degToRad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.min(1, math.sqrt(a)));
}

/// Relèvement initial du grand cercle de (lat1, lng1) vers (lat2, lng2),
/// en degrés depuis le nord géographique, sens horaire, dans [0, 360[.
double initialBearingDegrees(
  double lat1,
  double lng1,
  double lat2,
  double lng2,
) {
  final phi1 = degToRad(lat1);
  final phi2 = degToRad(lat2);
  final dLambda = degToRad(lng2 - lng1);
  final y = math.sin(dLambda) * math.cos(phi2);
  final x =
      math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(dLambda);
  return normalizeDegrees(radToDeg(math.atan2(y, x)));
}

/// Points intermédiaires du grand cercle entre deux positions (interpolation
/// sphérique), pour tracer la route la plus courte sur une carte.
List<({double lat, double lng})> greatCirclePoints(
  double lat1,
  double lng1,
  double lat2,
  double lng2, {
  int segments = 96,
}) {
  final phi1 = degToRad(lat1), lambda1 = degToRad(lng1);
  final phi2 = degToRad(lat2), lambda2 = degToRad(lng2);
  // Distance angulaire (radians) entre les deux points.
  final delta = haversineDistanceKm(lat1, lng1, lat2, lng2) / earthRadiusKm;
  if (delta < 1e-9) return [(lat: lat1, lng: lng1), (lat: lat2, lng: lng2)];
  final points = <({double lat, double lng})>[];
  for (var i = 0; i <= segments; i++) {
    final f = i / segments;
    final a = math.sin((1 - f) * delta) / math.sin(delta);
    final b = math.sin(f * delta) / math.sin(delta);
    final x =
        a * math.cos(phi1) * math.cos(lambda1) +
        b * math.cos(phi2) * math.cos(lambda2);
    final y =
        a * math.cos(phi1) * math.sin(lambda1) +
        b * math.cos(phi2) * math.sin(lambda2);
    final z = a * math.sin(phi1) + b * math.sin(phi2);
    points.add((
      lat: radToDeg(math.atan2(z, math.sqrt(x * x + y * y))),
      lng: radToDeg(math.atan2(y, x)),
    ));
  }
  return points;
}

/// Coupe une ligne là où elle traverse l'antiméridien (±180°), pour éviter
/// qu'elle ne traverse toute la carte.
List<List<({double lat, double lng})>> splitAtAntimeridian(
  List<({double lat, double lng})> points,
) {
  final segments = <List<({double lat, double lng})>>[[]];
  for (final p in points) {
    final current = segments.last;
    if (current.isNotEmpty && (p.lng - current.last.lng).abs() > 180) {
      segments.add([p]);
    } else {
      current.add(p);
    }
  }
  return segments;
}
