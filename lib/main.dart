import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'app.dart';
import 'core/platform/web_preview.dart';
import 'core/storage/key_value_store.dart';
import 'features/location/data/cities_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Base complète des fuseaux IANA, alias compris (ex. « Europe/Oslo »,
  // utilisés par GeoNames) : nécessaire pour l'heure d'été de chaque ville.
  tzdata.initializeTimeZones();

  await Hive.initFlutter();
  final store = await HiveKeyValueStore.open();
  final cities = await CitiesDatabase.openFromAssets();

  // La boussole n'a de sens qu'en portrait.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        citiesDatabaseProvider.overrideWithValue(cities),
        if (kIsWeb) ...webPreviewOverrides,
      ],
      child: const PrayerApp(),
    ),
  );
}
