import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/compass_math.dart';

/// Mesure brute envoyée par le code natif.
class CompassReading {
  const CompassReading({
    required this.magneticHeading,
    required this.accuracy,
    this.fieldMicroTesla,
  });

  /// Cap magnétique en degrés (0 = nord magnétique, sens horaire).
  final double magneticHeading;
  final CompassAccuracy accuracy;

  /// Intensité du champ magnétique mesuré (µT), si disponible.
  final double? fieldMicroTesla;
}

/// Erreur : l'appareil n'a pas de capteur de boussole.
class CompassUnavailableException implements Exception {
  const CompassUnavailableException();
}

/// Source du cap de l'appareil.
///
/// Le cap est fourni par un canal natif (voir `MainActivity.kt` et
/// `AppDelegate.swift`) plutôt que par un package tiers :
/// - Android : capteur « vecteur de rotation » (fusion magnétomètre,
///   accéléromètre et gyroscope), plus stable qu'un magnétomètre brut, et
///   précision fournie par le système ;
/// - iOS : CLLocationManager (cap calibré par iOS et précision en degrés).
abstract class HeadingSource {
  Stream<CompassReading> readings();
}

class PlatformHeadingSource implements HeadingSource {
  const PlatformHeadingSource();

  static const _channel = EventChannel('heures_de_priere/heading');

  @override
  Stream<CompassReading> readings() => _channel
      .receiveBroadcastStream()
      .handleError(
        (Object e) => throw const CompassUnavailableException(),
        test: (e) => e is PlatformException && e.code == 'NO_SENSOR',
      )
      .map((event) {
        final map = (event as Map<Object?, Object?>).cast<String, Object?>();
        final platform = map['platform'] as String?;
        return CompassReading(
          magneticHeading: (map['heading']! as num).toDouble(),
          accuracy: platform == 'ios'
              ? accuracyFromDegrees((map['accuracy'] as num?)?.toDouble())
              : accuracyFromAndroidStatus((map['accuracy'] as num?)?.toInt()),
          fieldMicroTesla: (map['field'] as num?)?.toDouble(),
        );
      });
}

final headingSourceProvider = Provider<HeadingSource>(
  (ref) => const PlatformHeadingSource(),
);
