import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/core/storage/key_value_store.dart';
import 'package:heures_de_priere/features/location/application/location_controller.dart';
import 'package:heures_de_priere/features/location/data/cities_database.dart';
import 'package:heures_de_priere/features/location/data/gps_service.dart';
import 'package:heures_de_priere/features/location/domain/place.dart';
import 'package:heures_de_priere/shared/utils/text_normalizer.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// GPS simulé.
class _FakeGps extends GpsService {
  _FakeGps(this.result);
  GpsResult result;
  int calls = 0;

  @override
  Future<GpsResult> currentPosition({bool requestPermission = true}) async {
    calls++;
    return result;
  }
}

void main() {
  late CitiesDatabase db;

  setUpAll(() async {
    sqfliteFfiInit();
    // Ouvre directement l'asset (lecture seule), comme sur l'appareil.
    final raw = await databaseFactoryFfi.openDatabase(
      p.absolute(CitiesDatabase.assetPath),
      options: OpenDatabaseOptions(readOnly: true),
    );
    db = CitiesDatabase(raw);
  });

  tearDownAll(() => db.close());

  group('Normalisation de la recherche', () {
    test('accents, casse et ponctuation', () {
      expect(normalizeForSearch('  Saint-Étienne '), 'saint etienne');
      expect(normalizeForSearch('Łódź'), 'lodz');
      expect(normalizeForSearch('Ærøskøbing'), 'aeroskobing');
    });

    test('arabe : tashkil et variantes de lettres', () {
      expect(normalizeForSearch('مَكَّة'), 'مكه');
      expect(normalizeForSearch('إسطنبول'), 'اسطنبول');
    });
  });

  group('Base des villes (GeoNames)', () {
    test('pays : noms en trois langues et drapeau', () async {
      final countries = await db.countries();
      expect(countries.length, greaterThan(200));
      final fr = countries.firstWhere((c) => c.code == 'FR');
      expect(fr.nameFr, 'France');
      expect(fr.nameAr, 'فرنسا');
      expect(fr.flag, '🇫🇷');
    });

    test('recherche de pays en français, anglais ou arabe', () async {
      Future<List<String>> codes(String q) async => (await db.searchCountries(
        q,
        languageCode: 'fr',
      )).map((c) => c.code).toList();
      expect(await codes('alg'), contains('DZ'));
      expect(await codes('Morocco'), contains('MA'));
      expect(await codes('المغرب'), contains('MA'));
      expect(await codes('egypte'), contains('EG'));
    });

    test('recherche de villes par nom français ou arabe', () async {
      final caire = await db.searchCities(query: 'le caire');
      expect(caire.first.name, 'Cairo');
      expect(caire.first.countryCode, 'EG');
      final mecque = await db.searchCities(query: 'La Mecque');
      expect(mecque.first.timeZone, 'Asia/Riyadh');
      final arabic = await db.searchCities(query: 'القاهرة');
      expect(arabic.first.name, 'Cairo');
    });

    test(
      'recherche limitée à un pays, villes les plus peuplées d\'abord',
      () async {
        final paris = await db.searchCities(query: 'paris', countryCode: 'FR');
        expect(paris.first.name, 'Paris');
        expect(paris.first.timeZone, 'Europe/Paris');
        expect(paris.every((p) => p.countryCode == 'FR'), isTrue);
        final top = await db.searchCities(
          query: '',
          countryCode: 'MA',
          limit: 3,
        );
        expect(top.map((p) => p.name), contains('Casablanca'));
      },
    );

    test('les caractères spéciaux de LIKE sont neutralisés', () async {
      expect(await db.searchCities(query: '%'), isNotEmpty); // vide => top
      expect(await db.searchCities(query: '_zzz_'), isEmpty);
    });

    test('géocodage inverse hors ligne', () async {
      final paris = await db.nearestCity(48.8570, 2.3510);
      expect(paris?.name, 'Paris');
      // Banlieue : la commune elle-même, pas Paris.
      final saintDenis = await db.nearestCity(48.9362, 2.3574);
      expect(saintDenis?.name, 'Saint-Denis');
      final lyon = await db.nearestCity(45.7640, 4.8357);
      expect(lyon?.name, 'Lyon');
      final oslo = await db.nearestCity(59.91, 10.75);
      expect(oslo?.name, 'Oslo');
      // Plein océan Pacifique : on trouve quand même une ville.
      expect(await db.nearestCity(-40, -130), isNotNull);
    });
  });

  group('Contrôleur de localisation', () {
    late ProviderContainer container;
    late _FakeGps gps;
    late InMemoryKeyValueStore store;

    setUp(() {
      gps = _FakeGps(const GpsSuccess(48.8566, 2.3522));
      store = InMemoryKeyValueStore();
      container = ProviderContainer(
        overrides: [
          keyValueStoreProvider.overrideWithValue(store),
          citiesDatabaseProvider.overrideWithValue(db),
          gpsServiceProvider.overrideWithValue(gps),
        ],
      );
    });

    tearDown(() => container.dispose());

    LocationController controller() =>
        container.read(locationControllerProvider.notifier);

    test('GPS : ville détectée, coordonnées exactes conservées', () async {
      final result = await controller().locateWithGps();
      expect(result, isA<GpsSuccess>());
      final current = container.read(currentPlaceProvider)!;
      expect(current.name, 'Paris');
      expect(current.fromGps, isTrue);
      expect(current.latitude, 48.8566);
      expect(current.timeZone, 'Europe/Paris');
    });

    test('GPS refusé : rien ne change', () async {
      gps.result = const GpsFailure(GpsFailureReason.deniedForever);
      final result = await controller().locateWithGps();
      expect(result, isA<GpsFailure>());
      expect(container.read(currentPlaceProvider), isNull);
    });

    test('favoris : ajout, changement, suppression, persistance', () async {
      final cairo = (await db.searchCities(query: 'le caire')).first;
      final oslo = (await db.searchCities(query: 'oslo')).first;
      await controller().select(cairo);
      await controller().select(oslo);
      var s = container.read(locationControllerProvider);
      expect(s.current, oslo);
      expect(s.favorites.map((p) => p.name), ['Oslo', 'Cairo']);

      // Re-sélection : pas de doublon, passe en tête.
      await controller().select(cairo);
      s = container.read(locationControllerProvider);
      expect(s.favorites.map((p) => p.name), ['Cairo', 'Oslo']);

      // Suppression du lieu courant : le favori suivant prend le relais.
      await controller().removeFavorite(cairo);
      s = container.read(locationControllerProvider);
      expect(s.current, oslo);

      // Relecture depuis le stockage.
      final restored = LocationState.fromJson(
        store.getJson(LocationController.storageKey)!,
      );
      expect(restored.current?.name, 'Oslo');
      expect(restored.favorites.length, 1);
    });

    test(
      'mise à jour automatique seulement après un vrai déplacement',
      () async {
        await controller().locateWithGps();
        await controller().setAutoUpdate(true);

        // Déplacement de quelques centaines de mètres : pas de changement.
        gps.result = const GpsSuccess(48.8600, 2.3500);
        await controller().refreshIfTravelling();
        expect(container.read(currentPlaceProvider)!.latitude, 48.8566);

        // Voyage à Lyon.
        gps.result = const GpsSuccess(45.7640, 4.8357);
        await controller().refreshIfTravelling();
        final current = container.read(currentPlaceProvider)!;
        expect(current.name, 'Lyon');
        expect(current.fromGps, isTrue);
      },
    );

    test(
      'pas de mise à jour automatique si l\'option est désactivée',
      () async {
        await controller().locateWithGps();
        gps.result = const GpsSuccess(45.7640, 4.8357);
        final before = gps.calls;
        await controller().refreshIfTravelling();
        expect(gps.calls, before);
        expect(container.read(currentPlaceProvider)!.name, 'Paris');
      },
    );
  });

  test('Place : sérialisation JSON', () {
    const p = Place(
      id: 1,
      name: 'Makkah',
      nameFr: 'La Mecque',
      nameAr: 'مكة المكرمة',
      countryCode: 'SA',
      latitude: 21.4,
      longitude: 39.8,
      timeZone: 'Asia/Riyadh',
    );
    final back = Place.fromJson(p.toJson());
    expect(back, p);
    expect(back.localizedName('fr'), 'La Mecque');
    expect(back.localizedName('ar'), 'مكة المكرمة');
    expect(back.localizedName('en'), 'Makkah');
  });
}
