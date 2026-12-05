import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/utils/geo_math.dart';
import '../../location/application/location_controller.dart';
import '../data/browser_compass_stub.dart'
    if (dart.library.js_interop) '../data/browser_compass_web.dart';
import '../data/heading_service.dart';
import '../domain/compass_math.dart';
import '../domain/qibla_calculator.dart';

/// Direction et distance de la Qibla depuis le lieu courant.
final qiblaInfoProvider = Provider<QiblaInfo?>((ref) {
  final place = ref.watch(currentPlaceProvider);
  return place == null ? null : computeQibla(place.latitude, place.longitude);
});

/// Déclinaison magnétique au lieu courant (WMM-2025), en degrés.
final declinationProvider = Provider<double>((ref) {
  final place = ref.watch(currentPlaceProvider);
  if (place == null) return 0;
  return magneticDeclination(place.latitude, place.longitude, DateTime.now());
});

/// État de la boussole affiché à l'écran.
class CompassState {
  const CompassState({
    required this.trueHeading,
    required this.qiblaBearing,
    required this.delta,
    required this.aligned,
    required this.accuracy,
    required this.interference,
  });

  /// Cap géographique lissé de l'appareil (degrés).
  final double trueHeading;
  final double qiblaBearing;

  /// Rotation à effectuer pour faire face à la Qibla (positif = droite).
  final double delta;
  final bool aligned;
  final CompassAccuracy accuracy;
  final bool interference;

  bool get needsCalibration =>
      interference ||
      accuracy == CompassAccuracy.low ||
      accuracy == CompassAccuracy.unreliable;
}

/// Flux de l'état de la boussole : lissage, correction de déclinaison,
/// alignement avec hystérésis.
///
/// Pas de nouvel essai automatique en cas d'erreur : une erreur signifie
/// l'absence de capteur, et l'écran propose alors la carte.
final compassStateProvider = StreamProvider.autoDispose<CompassState>(
  retry: (_, _) => null,
  (ref) {
    final qibla = ref.watch(qiblaInfoProvider);
    final declination = ref.watch(declinationProvider);
    final source = ref.watch(headingSourceProvider);
    if (qibla == null) return const Stream.empty();

    final smoother = HeadingSmoother();
    var aligned = false;
    return source.readings().map((r) {
      final heading = smoother.add(
        trueHeadingFromMagnetic(r.magneticHeading, declination),
      );
      final delta = signedAngleDifference(heading, qibla.bearing);
      aligned = computeAligned(deltaDegrees: delta, wasAligned: aligned);
      return CompassState(
        trueHeading: heading,
        qiblaBearing: qibla.bearing,
        delta: delta,
        aligned: aligned,
        accuracy: r.accuracy,
        interference: isMagneticInterference(r.fieldMicroTesla),
      );
    });
  },
);

/// Autorisation d'accès aux capteurs d'orientation (aperçu web sur Safari
/// iOS uniquement ; partout ailleurs, aucune autorisation n'est nécessaire).
enum CompassPermission { notNeeded, required, granted, denied }

class CompassPermissionController extends Notifier<CompassPermission> {
  @override
  CompassPermission build() => kIsWeb && compassNeedsPermission()
      ? CompassPermission.required
      : CompassPermission.notNeeded;

  /// À appeler directement depuis le toucher d'un bouton : Safari n'affiche
  /// sa demande qu'à la suite d'un geste de l'utilisateur.
  Future<void> request() async {
    final result = await requestCompassPermission();
    state = result == 'granted'
        ? CompassPermission.granted
        : CompassPermission.denied;
  }
}

final compassPermissionProvider =
    NotifierProvider<CompassPermissionController, CompassPermission>(
      CompassPermissionController.new,
    );

/// Vrai quand la boussole peut être écoutée.
extension CompassPermissionX on CompassPermission {
  bool get allowsReading =>
      this == CompassPermission.notNeeded || this == CompassPermission.granted;
}
