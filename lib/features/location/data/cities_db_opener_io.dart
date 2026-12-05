import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Version mobile : copie l'asset dans le dossier des bases (une seule fois
/// par version), puis l'ouvre en lecture seule.
Future<Database> openCitiesDatabase(String assetPath, int version) async {
  final dir = await getDatabasesPath();
  final file = File(p.join(dir, 'cities_v$version.db'));
  if (!file.existsSync()) {
    await Directory(dir).create(recursive: true);
    // Nettoyage des anciennes versions.
    for (var v = 1; v < version; v++) {
      final old = File(p.join(dir, 'cities_v$v.db'));
      if (old.existsSync()) await old.delete();
    }
    final data = await rootBundle.load(assetPath);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    await tmp.rename(file.path);
  }
  return openReadOnlyDatabase(file.path);
}
