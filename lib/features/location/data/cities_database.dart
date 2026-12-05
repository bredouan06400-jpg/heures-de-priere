import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../shared/utils/geo_math.dart';
import '../../../shared/utils/text_normalizer.dart';
import '../domain/place.dart';
import 'cities_db_opener_io.dart'
    if (dart.library.js_interop) 'cities_db_opener_web.dart';

/// Accès hors ligne à la base GeoNames embarquée (`assets/db/cities.db`).
///
/// La base est générée par `tool/build_cities_db.py`. Elle contient les villes
/// de plus de 15 000 habitants, avec nom arabe, nom français, coordonnées et
/// fuseau horaire IANA.
class CitiesDatabase {
  CitiesDatabase(this._db);

  /// À incrémenter à chaque nouvelle version de l'asset : force la recopie.
  static const assetVersion = 3;
  static const assetPath = 'assets/db/cities.db';

  /// Réglages du géocodage inverse (voir [nearestCity]).
  static const districtPenaltyKm = 5.0;
  static const candidateRadiusKm = 15.0;
  static const populationWeightKm = 4.0;

  final Database _db;
  List<Country>? _countriesCache;

  /// Ouvre la base embarquée en lecture seule : fichier sur mobile, stockage
  /// du navigateur pour l'aperçu web.
  static Future<CitiesDatabase> openFromAssets() async =>
      CitiesDatabase(await openCitiesDatabase(assetPath, assetVersion));

  /// Tous les pays présents dans la base (mis en cache).
  Future<List<Country>> countries() async {
    if (_countriesCache != null) return _countriesCache!;
    final rows = await _db.query('countries');
    return _countriesCache = [
      for (final r in rows)
        Country(
          code: r['code']! as String,
          nameEn: r['name_en']! as String,
          nameFr: r['name_fr']! as String,
          nameAr: r['name_ar']! as String,
        ),
    ];
  }

  /// Pays filtrés par recherche, triés par nom dans la langue demandée.
  Future<List<Country>> searchCountries(
    String query, {
    required String languageCode,
  }) async {
    final all = await countries();
    final q = normalizeForSearch(query);
    final filtered = q.isEmpty
        ? all.toList()
        : all.where((c) {
            final names = [
              c.nameFr,
              c.nameEn,
              c.nameAr,
              c.code,
            ].map(normalizeForSearch);
            return names.any((n) => n.contains(q));
          }).toList();
    filtered.sort(
      (a, b) =>
          normalizeForSearch(a.localizedName(languageCode))
              .compareTo(normalizeForSearch(b.localizedName(languageCode))),
    );
    return filtered;
  }

  /// Recherche de villes (autocomplétion).
  ///
  /// - [countryCode] : limite la recherche à un pays (facultatif) ;
  /// - [query] vide : renvoie les plus grandes villes ;
  /// - les villes dont le nom commence par la saisie passent en premier,
  ///   puis tri par population.
  Future<List<Place>> searchCities({
    required String query,
    String? countryCode,
    int limit = 50,
  }) async {
    final q = normalizeForSearch(query);
    final where = <String>[];
    final args = <Object?>[];
    if (countryCode != null) {
      where.add('country = ?');
      args.add(countryCode);
    }
    if (q.isNotEmpty) {
      // La colonne `search` commence par une espace et sépare les noms par « | ».
      where.add("search LIKE ? ESCAPE '\\'");
      args.add('% ${_escapeLike(q)}%');
    }
    final orderArgs = <Object?>[];
    var orderBy = 'population DESC';
    if (q.isNotEmpty) {
      orderBy = "CASE WHEN search LIKE ? ESCAPE '\\' THEN 0 ELSE 1 END, population DESC";
      orderArgs.add(' ${_escapeLike(q)}%');
    }
    final rows = await _db.rawQuery(
      'SELECT * FROM cities '
      '${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')} '}'
      'ORDER BY $orderBy LIMIT ?',
      [...args, ...orderArgs, limit],
    );
    return rows.map(_placeFromRow).toList();
  }

  Future<Place?> cityById(int id) async {
    final rows = await _db.query('cities', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : _placeFromRow(rows.first);
  }

  /// Géocodage inverse hors ligne : ville correspondant à la position.
  ///
  /// 1. On interroge une fenêtre de latitude de plus en plus large (index sur
  ///    `lat`) jusqu'à trouver la ville la plus proche.
  /// 2. Parmi les villes à moins de [candidateRadiusKm] de plus que celle-ci,
  ///    on choisit le meilleur score « distance − poids × log10(population) ».
  ///    Ainsi « Paris » est préféré à « Paris 04 Hôtel-de-Ville » au centre de
  ///    Paris, alors qu'une banlieue comme Saint-Denis reste bien détectée.
  ///    Les quartiers (PPLX) reçoivent en plus une pénalité.
  Future<Place?> nearestCity(double lat, double lng) async {
    for (final window in const [0.5, 2.0, 8.0, 30.0, 180.0]) {
      final rows = await _db.query(
        'cities',
        where: 'lat BETWEEN ? AND ?',
        whereArgs: [lat - window, lat + window],
      );
      if (rows.isEmpty) continue;
      final distances = [
        for (final r in rows)
          haversineDistanceKm(
            lat,
            lng,
            (r['lat']! as num).toDouble(),
            (r['lng']! as num).toDouble(),
          ),
      ];
      final minDist = distances.reduce(math.min);
      // Le résultat n'est fiable que si la distance trouvée est couverte par
      // la fenêtre (1° de latitude ≈ 111 km).
      if (minDist > window * 111 && window < 180) continue;

      Map<String, Object?>? best;
      var bestScore = double.infinity;
      for (var i = 0; i < rows.length; i++) {
        if (distances[i] > minDist + candidateRadiusKm) continue;
        final r = rows[i];
        final population = math.max((r['population'] as int?) ?? 0, 1000);
        final score =
            distances[i] -
            populationWeightKm * math.log(population) / math.ln10 +
            (r['is_district'] == 1 ? districtPenaltyKm : 0);
        if (score < bestScore) {
          bestScore = score;
          best = r;
        }
      }
      return best == null ? null : _placeFromRow(best);
    }
    return null;
  }

  Future<void> close() => _db.close();

  static String _escapeLike(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  static Place _placeFromRow(Map<String, Object?> r) => Place(
    id: r['id']! as int,
    name: r['name']! as String,
    nameFr: r['name_fr'] as String?,
    nameAr: r['name_ar'] as String?,
    admin1: r['admin1'] as String?,
    countryCode: r['country']! as String,
    latitude: (r['lat']! as num).toDouble(),
    longitude: (r['lng']! as num).toDouble(),
    timeZone: r['tz']! as String,
    population: (r['population'] as int?) ?? 0,
  );
}

/// Fourni dans `main()` via `overrideWithValue`.
final citiesDatabaseProvider = Provider<CitiesDatabase>(
  (ref) => throw UnimplementedError('citiesDatabaseProvider non initialisé'),
);
