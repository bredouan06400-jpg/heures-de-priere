import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';

/// Stockage clé-valeur local (aucune donnée ne quitte l'appareil).
///
/// Les objets sont stockés en JSON : pas de génération de code, et un format
/// lisible et facile à faire évoluer.
abstract class KeyValueStore {
  String? getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);

  Map<String, Object?>? getJson(String key) {
    final raw = getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, Object?>;
    } on FormatException {
      return null;
    }
  }

  Future<void> setJson(String key, Map<String, Object?> value) =>
      setString(key, jsonEncode(value));
}

/// Implémentation Hive (production).
class HiveKeyValueStore extends KeyValueStore {
  HiveKeyValueStore(this._box);

  static const boxName = 'app_store';

  final Box<String> _box;

  static Future<HiveKeyValueStore> open() async =>
      HiveKeyValueStore(await Hive.openBox<String>(boxName));

  @override
  String? getString(String key) => _box.get(key);

  @override
  Future<void> setString(String key, String value) => _box.put(key, value);

  @override
  Future<void> remove(String key) => _box.delete(key);
}

/// Implémentation en mémoire (tests).
class InMemoryKeyValueStore extends KeyValueStore {
  final Map<String, String> _data = {};

  @override
  String? getString(String key) => _data[key];

  @override
  Future<void> setString(String key, String value) async => _data[key] = value;

  @override
  Future<void> remove(String key) async => _data.remove(key);
}

/// Fourni dans `main()` via `overrideWithValue`.
final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => throw UnimplementedError('keyValueStoreProvider non initialisé'),
);
