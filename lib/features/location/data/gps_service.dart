import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'browser_geolocation_stub.dart'
    if (dart.library.js_interop) 'browser_geolocation_web.dart';

/// Résultat d'une demande de position.
sealed class GpsResult {
  const GpsResult();
}

class GpsSuccess extends GpsResult {
  const GpsSuccess(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
}

enum GpsFailureReason { serviceDisabled, denied, deniedForever, timeout, error }

class GpsFailure extends GpsResult {
  const GpsFailure(this.reason);
  final GpsFailureReason reason;
}

/// Accès au GPS. La position n'est jamais envoyée vers un serveur :
/// elle sert uniquement aux calculs locaux.
class GpsService {
  const GpsService();

  /// Demande l'autorisation si nécessaire puis lit la position.
  /// Une précision moyenne suffit largement (heures de prière et Qibla).
  Future<GpsResult> currentPosition({bool requestPermission = true}) async {
    if (kIsWeb) return _browserPosition();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const GpsFailure(GpsFailureReason.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
        case LocationPermission.unableToDetermine:
          return const GpsFailure(GpsFailureReason.denied);
        case LocationPermission.deniedForever:
          return const GpsFailure(GpsFailureReason.deniedForever);
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          break;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return GpsSuccess(position.latitude, position.longitude);
    } on LocationServiceDisabledException {
      return const GpsFailure(GpsFailureReason.serviceDisabled);
    } on PermissionDeniedException {
      return const GpsFailure(GpsFailureReason.denied);
    } on Exception catch (e) {
      // TimeoutException ou erreur de plateforme.
      return GpsFailure(
        e.toString().contains('Timeout')
            ? GpsFailureReason.timeout
            : GpsFailureReason.error,
      );
    }
  }

  /// Aperçu web : le navigateur affiche lui-même la demande d'autorisation.
  /// Toute erreur est convertie en [GpsFailure] (jamais d'exception).
  Future<GpsResult> _browserPosition() async {
    try {
      final p = await browserPosition().timeout(const Duration(seconds: 35));
      return GpsSuccess(p.latitude, p.longitude);
    } on BrowserGeolocationError catch (e) {
      return GpsFailure(switch (e.code) {
        1 => GpsFailureReason.deniedForever,
        3 => GpsFailureReason.timeout,
        _ => GpsFailureReason.error,
      });
    } on TimeoutException {
      return const GpsFailure(GpsFailureReason.timeout);
    } on Object {
      return const GpsFailure(GpsFailureReason.error);
    }
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}

final gpsServiceProvider = Provider<GpsService>((ref) => const GpsService());
