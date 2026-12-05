/// Modèles du module Localisation.
library;

/// Un pays de la base embarquée.
class Country {
  const Country({
    required this.code,
    required this.nameEn,
    required this.nameFr,
    required this.nameAr,
  });

  /// Code ISO 3166-1 alpha-2 (ex. « FR »).
  final String code;
  final String nameEn;
  final String nameFr;
  final String nameAr;

  /// Nom dans la langue de l'interface (fr, ar, sinon anglais).
  String localizedName(String languageCode) => switch (languageCode) {
    'fr' => nameFr,
    'ar' => nameAr,
    _ => nameEn,
  };

  /// Drapeau en emoji, construit à partir du code pays (aucune image à embarquer).
  String get flag => countryFlag(code);
}

/// Construit l'emoji drapeau d'un code ISO à deux lettres.
String countryFlag(String code) {
  if (code.length != 2) return '🏳️';
  const base = 0x1F1E6 - 0x41; // indicateur régional « A » moins « A » ASCII
  final upper = code.toUpperCase();
  return String.fromCharCodes([
    base + upper.codeUnitAt(0),
    base + upper.codeUnitAt(1),
  ]);
}

/// Un lieu utilisable pour les calculs : ville de la base ou position GPS.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.timeZone,
    this.nameFr,
    this.nameAr,
    this.admin1,
    this.population = 0,
    this.fromGps = false,
  });

  factory Place.fromJson(Map<String, Object?> json) => Place(
    id: json['id']! as int,
    name: json['name']! as String,
    nameFr: json['nameFr'] as String?,
    nameAr: json['nameAr'] as String?,
    admin1: json['admin1'] as String?,
    countryCode: json['countryCode']! as String,
    latitude: (json['latitude']! as num).toDouble(),
    longitude: (json['longitude']! as num).toDouble(),
    timeZone: json['timeZone']! as String,
    population: (json['population'] as int?) ?? 0,
    fromGps: (json['fromGps'] as bool?) ?? false,
  );

  /// Identifiant GeoNames de la ville (ou de la ville la plus proche pour le GPS).
  final int id;

  /// Nom principal (GeoNames, en écriture latine).
  final String name;
  final String? nameFr;
  final String? nameAr;

  /// Région / État, utile pour distinguer les homonymes (Paris, Texas…).
  final String? admin1;
  final String countryCode;
  final double latitude;
  final double longitude;

  /// Fuseau horaire IANA (ex. « Europe/Paris »).
  final String timeZone;
  final int population;

  /// Vrai si la position vient du GPS (coordonnées exactes de l'utilisateur).
  final bool fromGps;

  String localizedName(String languageCode) => switch (languageCode) {
    'ar' => nameAr ?? nameFr ?? name,
    'fr' => nameFr ?? name,
    _ => name,
  };

  /// Clé d'unicité pour les favoris.
  String get key => fromGps ? 'gps' : 'city:$id';

  Place copyWith({double? latitude, double? longitude, bool? fromGps}) => Place(
    id: id,
    name: name,
    nameFr: nameFr,
    nameAr: nameAr,
    admin1: admin1,
    countryCode: countryCode,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    timeZone: timeZone,
    population: population,
    fromGps: fromGps ?? this.fromGps,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'nameFr': nameFr,
    'nameAr': nameAr,
    'admin1': admin1,
    'countryCode': countryCode,
    'latitude': latitude,
    'longitude': longitude,
    'timeZone': timeZone,
    'population': population,
    'fromGps': fromGps,
  };

  @override
  bool operator ==(Object other) =>
      other is Place &&
      other.key == key &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(key, latitude, longitude);
}
