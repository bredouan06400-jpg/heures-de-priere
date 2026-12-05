/// Version mobile : jamais utilisée (le GPS passe par geolocator).
class BrowserGeolocationError implements Exception {
  const BrowserGeolocationError(this.code);
  final int code;
}

Future<({double latitude, double longitude})> browserPosition() =>
    throw UnsupportedError('Géolocalisation du navigateur : web uniquement');
