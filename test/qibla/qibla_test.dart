import 'package:adhan/adhan.dart' as adhan;
import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/features/qibla/domain/compass_math.dart';
import 'package:heures_de_priere/features/qibla/domain/qibla_calculator.dart';
import 'package:heures_de_priere/features/qibla/presentation/qibla_screen.dart';
import 'package:heures_de_priere/shared/utils/geo_math.dart';

void main() {
  test('Point cardinal le plus proche (8 directions)', () {
    const points = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    expect(compassPointName(0, points), 'N');
    expect(compassPointName(22, points), 'N');
    expect(compassPointName(23, points), 'NE');
    expect(compassPointName(119, points), 'SE');
    expect(compassPointName(350, points), 'N');
    expect(compassPointName(-90, points), 'O');
  });

  group('Direction de la Qibla (grand cercle)', () {
    // Valeurs publiées par le projet Adhan (tests de référence).
    const cases = <String, List<double>>{
      'Washington DC': [38.9072, -77.0369, 56.560],
      'New York': [40.7128, -74.0059, 58.4817],
      'San Francisco': [37.7749, -122.4194, 18.843],
      'Anchorage': [61.2181, -149.9003, 350.883],
      'Sydney': [-33.8688, 151.2093, 277.4996],
      'Auckland': [-36.8485, 174.7633, 261.197],
      'Londres': [51.5074, -0.1278, 118.987],
      'Islamabad': [33.7294, 73.0931, 255.882],
      'Tokyo': [35.6895, 139.6917, 293.021],
    };

    cases.forEach((city, v) {
      test(city, () {
        final q = computeQibla(v[0], v[1]);
        expect(q.bearing, closeTo(v[2], 0.05));
      });
    });

    test('Cohérent avec l\'implémentation de la bibliothèque Adhan', () {
      for (final lat in [-60.0, -30.0, 0.0, 30.0, 60.0]) {
        for (final lng in [-170.0, -90.0, 0.0, 90.0, 170.0]) {
          final ours = computeQibla(lat, lng).bearing;
          final theirs = adhan.Qibla(adhan.Coordinates(lat, lng)).direction;
          expect(
            signedAngleDifference(ours, normalizeDegrees(theirs)).abs(),
            lessThan(0.01),
            reason: '($lat, $lng)',
          );
        }
      }
    });

    test('Distance jusqu\'à La Mecque', () {
      expect(computeQibla(48.8566, 2.3522).distanceKm, closeTo(4500, 30));
      expect(computeQibla(40.7128, -74.0060).distanceKm, closeTo(10300, 60));
      expect(computeQibla(21.4225, 39.8262).distanceKm, lessThan(0.1));
    });
  });

  group('Outils angulaires', () {
    test('normalisation et différence signée', () {
      expect(normalizeDegrees(-10), 350);
      expect(normalizeDegrees(370), 10);
      expect(signedAngleDifference(350, 10), 20);
      expect(signedAngleDifference(10, 350), -20);
      expect(signedAngleDifference(0, 180), 180);
    });
  });

  group('Boussole', () {
    test('le lissage ne saute pas au passage 359° → 0°', () {
      final s = HeadingSmoother(alpha: 0.5)..add(350);
      final v = s.add(10);
      expect(signedAngleDifference(0, v).abs(), lessThan(1));
    });

    test('le lissage converge vers la mesure stable', () {
      final s = HeadingSmoother(alpha: 0.2)..add(0);
      for (var i = 0; i < 60; i++) {
        s.add(90);
      }
      expect(s.value, closeTo(90, 0.5));
    });

    test('déclinaison magnétique WMM-2025 (ordre de grandeur)', () {
      final date = DateTime.utc(2026, 6, 1);
      // Paris : environ 2,5° Est ; New York : environ 12,5° Ouest.
      expect(
        magneticDeclination(48.8566, 2.3522, date),
        inInclusiveRange(1, 4),
      );
      expect(
        magneticDeclination(40.7128, -74.0060, date),
        inInclusiveRange(-14, -11),
      );
    });

    test('cap vrai = cap magnétique + déclinaison', () {
      expect(trueHeadingFromMagnetic(355, 10), 5);
      expect(trueHeadingFromMagnetic(5, -10), 355);
    });

    test('alignement avec hystérésis', () {
      expect(computeAligned(deltaDegrees: 2.9, wasAligned: false), isTrue);
      expect(computeAligned(deltaDegrees: 4, wasAligned: false), isFalse);
      expect(computeAligned(deltaDegrees: 4, wasAligned: true), isTrue);
      expect(computeAligned(deltaDegrees: -5, wasAligned: true), isFalse);
    });

    test('précision du capteur', () {
      expect(accuracyFromAndroidStatus(3), CompassAccuracy.high);
      expect(accuracyFromAndroidStatus(0), CompassAccuracy.unreliable);
      expect(accuracyFromAndroidStatus(null), CompassAccuracy.unknown);
      expect(accuracyFromDegrees(-1), CompassAccuracy.unreliable);
      expect(accuracyFromDegrees(10), CompassAccuracy.high);
      expect(accuracyFromDegrees(45), CompassAccuracy.low);
      expect(isMagneticInterference(45), isFalse);
      expect(isMagneticInterference(120), isTrue);
    });
  });

  group('Tracé sur la carte', () {
    test('le grand cercle relie bien les deux extrémités', () {
      final pts = greatCirclePoints(
        48.8566,
        2.3522,
        kaabaLatitude,
        kaabaLongitude,
      );
      expect(pts.first.lat, closeTo(48.8566, 1e-6));
      expect(pts.last.lng, closeTo(kaabaLongitude, 1e-6));
      // Chaque point intermédiaire est sur la route : la somme des distances
      // est égale à la distance totale.
      final mid = pts[pts.length ~/ 2];
      final total = haversineDistanceKm(
        48.8566,
        2.3522,
        kaabaLatitude,
        kaabaLongitude,
      );
      final viaMid =
          haversineDistanceKm(48.8566, 2.3522, mid.lat, mid.lng) +
          haversineDistanceKm(mid.lat, mid.lng, kaabaLatitude, kaabaLongitude);
      expect(viaMid, closeTo(total, 0.5));
    });

    test("coupure à l'antiméridien (Hawaï → La Mecque)", () {
      final pts = greatCirclePoints(
        21.3069,
        -157.8583,
        kaabaLatitude,
        kaabaLongitude,
      );
      final segments = splitAtAntimeridian(pts);
      expect(segments.length, 2);
      for (final s in segments) {
        for (var i = 1; i < s.length; i++) {
          expect((s[i].lng - s[i - 1].lng).abs(), lessThan(180));
        }
      }
    });
  });
}
