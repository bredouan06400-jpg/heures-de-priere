import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/key_value_store.dart';
import '../../prayer_times/domain/prayer_settings.dart';
import '../domain/learn_content.dart';

/// Lecture des fichiers JSON (remplaçable dans les tests).
typedef LearnAssetLoader = Future<String> Function(String path);

final learnAssetLoaderProvider = Provider<LearnAssetLoader>(
  (ref) => rootBundle.loadString,
);

/// Contenu dans une langue (fr, ar, en).
final learnContentProvider = FutureProvider.family<LearnContent, String>((
  ref,
  languageCode,
) async {
  final load = ref.watch(learnAssetLoaderProvider);
  final common = await load('assets/learn/common.json');
  final localized = await load('assets/learn/$languageCode.json');
  return LearnContent.parse(
    jsonDecode(common) as Map<String, Object?>,
    jsonDecode(localized) as Map<String, Object?>,
  );
});

/// Progression de l'utilisateur, conservée sur l'appareil.
class LearnProgress {
  const LearnProgress({
    this.completedLessons = const {},
    this.guidedCount = const {},
  });

  factory LearnProgress.fromJson(Map<String, Object?> json) => LearnProgress(
    completedLessons: {
      for (final id in (json['completedLessons'] as List<Object?>?) ?? const [])
        if (id is String) id,
    },
    guidedCount: {
      for (final p in PrayerName.values)
        if ((json['guidedCount'] as Map<String, Object?>?)?[p.name]
            case final int n)
          p: n,
    },
  );

  final Set<String> completedLessons;

  /// Nombre de prières guidées menées jusqu'au salam, par prière.
  final Map<PrayerName, int> guidedCount;

  Map<String, Object?> toJson() => {
    'completedLessons': completedLessons.toList()..sort(),
    'guidedCount': {for (final e in guidedCount.entries) e.key.name: e.value},
  };
}

class LearnProgressController extends Notifier<LearnProgress> {
  static const storageKey = 'learn_progress';

  @override
  LearnProgress build() {
    final json = ref.read(keyValueStoreProvider).getJson(storageKey);
    return json == null ? const LearnProgress() : LearnProgress.fromJson(json);
  }

  Future<void> _save(LearnProgress value) async {
    state = value;
    await ref.read(keyValueStoreProvider).setJson(storageKey, value.toJson());
  }

  Future<void> completeLesson(String id) => _save(
    LearnProgress(
      completedLessons: {...state.completedLessons, id},
      guidedCount: state.guidedCount,
    ),
  );

  Future<void> completeGuided(PrayerName prayer) => _save(
    LearnProgress(
      completedLessons: state.completedLessons,
      guidedCount: {
        ...state.guidedCount,
        prayer: (state.guidedCount[prayer] ?? 0) + 1,
      },
    ),
  );

  Future<void> reset() => _save(const LearnProgress());
}

final learnProgressProvider =
    NotifierProvider<LearnProgressController, LearnProgress>(
      LearnProgressController.new,
    );
