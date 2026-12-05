import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Version web (aperçu dans le navigateur) : SQLite compilé en WebAssembly.
///
/// La base embarquée est copiée dans le stockage du navigateur (IndexedDB)
/// sous un nom versionné, puis ouverte en lecture seule.
Future<Database> openCitiesDatabase(String assetPath, int version) async {
  final factory = databaseFactoryFfiWebNoWebWorker;
  final name = 'cities_v$version.db';
  if (!await factory.databaseExists(name)) {
    final data = await rootBundle.load(assetPath);
    await factory.writeDatabaseBytes(
      name,
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  }
  return factory.openDatabase(
    name,
    options: OpenDatabaseOptions(readOnly: true),
  );
}
