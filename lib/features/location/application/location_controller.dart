import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/key_value_store.dart';
import '../../../shared/utils/geo_math.dart';
import '../data/cities_database.dart';
import '../data/gps_service.dart';
import '../domain/place.dart';

/// État du module Localisation.
class LocationState {
  const LocationState({
    this.current,
    this.favorites = const [],
    this.autoUpdate = false,
  });

  factory LocationState.fromJson(Map<String, Object?> json) => LocationState(
    current: json['current'] == null
        ? null
        : Place.fromJson(json['current']! as Map<String, Object?>),
    favorites: [
      for (final f in (json['favorites'] as List<Object?>?) ?? const [])
        Place.fromJson(f! as Map<String, Object?>),
    ],
    autoUpdate: (json['autoUpdate'] as bool?) ?? false,
  );

  /// Lieu utilisé pour les calculs (null avant l'écran d'accueil).
  final Place? current;

  /// Villes favorites, dans l'ordre choisi par l'utilisateur.
  final List<Place> favorites;

  /// Mise à jour automatique de la position GPS à chaque ouverture.
  final bool autoUpdate;

  bool get hasLocation => current != null;

  LocationState copyWith({
    Place? current,
    List<Place>? favorites,
    bool? autoUpdate,
  }) => LocationState(
    current: current ?? this.current,
    favorites: favorites ?? this.favorites,
    autoUpdate: autoUpdate ?? this.autoUpdate,
  );

  Map<String, Object?> toJson() => {
    'current': current?.toJson(),
    'favorites': [for (final f in favorites) f.toJson()],
    'autoUpdate': autoUpdate,
  };
}

/// Distance minimale (km) avant de considérer que l'utilisateur a voyagé.
const double autoUpdateThresholdKm = 5;

class LocationController extends Notifier<LocationState> {
  static const storageKey = 'location_state';

  KeyValueStore get _store => ref.read(keyValueStoreProvider);

  @override
  LocationState build() {
    final json = ref.read(keyValueStoreProvider).getJson(storageKey);
    return json == null ? const LocationState() : LocationState.fromJson(json);
  }

  Future<void> _save(LocationState next) async {
    state = next;
    await _store.setJson(storageKey, next.toJson());
  }

  /// Choisit un lieu comme lieu courant et l'ajoute aux favoris.
  Future<void> select(Place place) async {
    final favorites = [
      for (final f in state.favorites)
        if (f.key != place.key) f,
    ];
    // Le lieu courant passe en tête de liste.
    await _save(
      state.copyWith(current: place, favorites: [place, ...favorites]),
    );
  }

  Future<void> removeFavorite(Place place) async {
    final favorites = [
      for (final f in state.favorites)
        if (f.key != place.key) f,
    ];
    final removingCurrent = state.current?.key == place.key;
    await _save(
      LocationState(
        current: removingCurrent
            ? (favorites.isEmpty ? null : favorites.first)
            : state.current,
        favorites: favorites,
        autoUpdate: state.autoUpdate,
      ),
    );
  }

  Future<void> setAutoUpdate(bool value) =>
      _save(state.copyWith(autoUpdate: value));

  /// Localise l'utilisateur par GPS, puis identifie la ville la plus proche
  /// (géocodage inverse 100 % hors ligne, dans la base embarquée).
  /// Les coordonnées exactes sont conservées pour les calculs.
  Future<GpsResult> locateWithGps({bool requestPermission = true}) async {
    final result = await ref
        .read(gpsServiceProvider)
        .currentPosition(requestPermission: requestPermission);
    if (result is GpsSuccess) {
      final place = await placeFromCoordinates(
        result.latitude,
        result.longitude,
      );
      if (place == null) return const GpsFailure(GpsFailureReason.error);
      await select(place);
    }
    return result;
  }

  Future<Place?> placeFromCoordinates(double lat, double lng) async {
    final city = await ref.read(citiesDatabaseProvider).nearestCity(lat, lng);
    return city?.copyWith(latitude: lat, longitude: lng, fromGps: true);
  }

  /// Appelé à l'ouverture de l'application : si l'option est active et que le
  /// lieu courant vient du GPS, on relit la position (sans redemander
  /// l'autorisation) et on met à jour si l'utilisateur s'est déplacé.
  Future<void> refreshIfTravelling() async {
    final current = state.current;
    if (!state.autoUpdate || current == null || !current.fromGps) return;
    final result = await ref
        .read(gpsServiceProvider)
        .currentPosition(requestPermission: false);
    if (result is! GpsSuccess) return;
    final moved = haversineDistanceKm(
      current.latitude,
      current.longitude,
      result.latitude,
      result.longitude,
    );
    if (moved < autoUpdateThresholdKm) return;
    final place = await placeFromCoordinates(result.latitude, result.longitude);
    if (place != null) await select(place);
  }
}

final locationControllerProvider =
    NotifierProvider<LocationController, LocationState>(LocationController.new);

/// Raccourci : lieu courant (null avant la configuration).
final currentPlaceProvider = Provider<Place?>(
  (ref) => ref.watch(locationControllerProvider.select((s) => s.current)),
);
