import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Erreur renvoyée par le navigateur (codes de l'API Geolocation :
/// 1 = refusé, 2 = position indisponible, 3 = délai dépassé).
class BrowserGeolocationError implements Exception {
  const BrowserGeolocationError(this.code);
  final int code;
}

/// Position via l'API du navigateur (aperçu web).
///
/// Appel direct plutôt que par geolocator : sur Safari (iOS), l'étape de
/// vérification des autorisations de geolocator peut ne jamais aboutir. Ici,
/// le navigateur affiche lui-même sa demande d'autorisation.
Future<({double latitude, double longitude})> browserPosition() {
  final completer = Completer<({double latitude, double longitude})>();
  final geolocation = web.window.navigator.geolocation;
  geolocation.getCurrentPosition(
    ((web.GeolocationPosition p) {
      if (!completer.isCompleted) {
        completer.complete((
          latitude: p.coords.latitude.toDouble(),
          longitude: p.coords.longitude.toDouble(),
        ));
      }
    }).toJS,
    ((web.GeolocationPositionError e) {
      if (!completer.isCompleted) {
        completer.completeError(BrowserGeolocationError(e.code));
      }
    }).toJS,
    web.PositionOptions(
      enableHighAccuracy: false,
      timeout: 30000,
      // Une position de moins de 10 minutes suffit (ville).
      maximumAge: 600000,
    ),
  );
  return completer.future;
}
