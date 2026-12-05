import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/features/learn/application/learn_providers.dart';
import 'package:heures_de_priere/features/learn/domain/guided_prayer.dart';
import 'package:heures_de_priere/features/learn/domain/learn_content.dart';
import 'package:heures_de_priere/features/prayer_times/domain/prayer_settings.dart';

Map<String, Object?> _read(String name) =>
    jsonDecode(File('assets/learn/$name.json').readAsStringSync())
        as Map<String, Object?>;

const _languages = ['fr', 'ar', 'en'];

void main() {
  final common = _read('common');

  group('Contenu JSON', () {
    for (final lang in _languages) {
      test('$lang : complet, cohérent et sourcé', () {
        final content = LearnContent.parse(common, _read(lang));
        expect(content.lessons, isNotEmpty);
        expect(content.disclaimer, isNotEmpty);
        for (final lesson in content.lessons) {
          expect(lesson.title.trim(), isNotEmpty, reason: lesson.id);
          expect(lesson.steps, isNotEmpty, reason: lesson.id);
          for (final s in lesson.steps) {
            expect(s.title.trim(), isNotEmpty, reason: s.id);
            expect(s.text.trim(), isNotEmpty, reason: s.id);
            expect(s.sources, isNotEmpty, reason: s.id);
          }
        }
        // Toutes les étapes de la prière guidée ont un texte.
        expect(content.guided.keys.toSet(), GuidedKind.all.toSet());
        for (final r in content.recitations.values) {
          expect(r.arabic.trim(), isNotEmpty, reason: r.id);
          // Traduction obligatoire hors arabe.
          if (lang != 'ar') expect(r.translation, isNotEmpty, reason: r.id);
        }
      });
    }

    test('aucune clé en trop dans les traductions', () {
      final commonSteps = {
        for (final l in common['lessons']! as List<Object?>)
          for (final s
              in (l! as Map<String, Object?>)['steps']! as List<Object?>)
            (s! as Map<String, Object?>)['id'],
      };
      for (final lang in _languages) {
        final local = _read(lang);
        expect(
          (local['steps']! as Map<String, Object?>).keys.toSet(),
          commonSteps,
          reason: lang,
        );
        expect(
          (local['recitations']! as Map<String, Object?>).keys.toSet(),
          (common['recitations']! as Map<String, Object?>).keys.toSet(),
          reason: lang,
        );
      }
    });

    test('le texte arabe ne contient que de l\'arabe', () {
      final latin = RegExp('[A-Za-z]');
      for (final r in LearnContent.parse(
        common,
        _read('fr'),
      ).recitations.values) {
        expect(latin.hasMatch(r.arabic), isFalse, reason: r.id);
      }
    });

    test('une référence mal écrite est refusée', () {
      expect(SourceRef.parse('quran:1:1-7').reference, '1:1-7');
      expect(SourceRef.parse('bukhari:757').kind, SourceKind.bukhari);
      expect(SourceRef.parse('consensus').kind, SourceKind.consensus);
      expect(() => SourceRef.parse('quran:1'), throwsFormatException);
      expect(() => SourceRef.parse('bukhari:abc'), throwsFormatException);
      expect(() => SourceRef.parse('tabari:12'), throwsFormatException);
    });

    test('une invocation inconnue est refusée', () {
      final broken = jsonDecode(jsonEncode(common)) as Map<String, Object?>;
      ((broken['guided']! as Map<String, Object?>)['takbir']!
          as Map<String, Object?>)['recitations'] = [
        'inexistante',
      ];
      expect(
        () => LearnContent.parse(broken, _read('fr')),
        throwsFormatException,
      );
    });
  });

  group('Prière guidée', () {
    int count(List<GuidedStep> s, String kind) =>
        s.where((x) => x.kind == kind).length;

    test('17 rak\'at par jour', () {
      expect(GuidedPrayerSpec.all.fold<int>(0, (a, s) => a + s.rakaat), 17);
    });

    for (final spec in GuidedPrayerSpec.all) {
      test('${spec.prayer.name} : structure', () {
        final steps = buildGuidedSequence(spec);
        expect(steps.first.kind, GuidedKind.intention);
        expect(steps.last.kind, GuidedKind.salam);
        expect(steps.last.rakaa, spec.rakaat);
        expect(count(steps, GuidedKind.takbir), 1);
        expect(count(steps, GuidedKind.fatiha), spec.rakaat);
        expect(count(steps, GuidedKind.ruku), spec.rakaat);
        expect(count(steps, GuidedKind.sujud), 2 * spec.rakaat);
        // Autre sourate dans les deux premières rak'at seulement.
        expect(count(steps, GuidedKind.surah), 2);
        expect(
          steps
              .where((s) => s.kind == GuidedKind.surah)
              .every((s) => s.rakaa <= 2),
          isTrue,
        );
        expect(
          count(steps, GuidedKind.tashahhudMiddle),
          spec.rakaat > 2 ? 1 : 0,
        );
        expect(count(steps, GuidedKind.tashahhudFinal), 1);
        expect(count(steps, GuidedKind.rise), spec.rakaat - 1);
      });
    }

    test('récitation à voix haute ou basse', () {
      final maghrib = buildGuidedSequence(GuidedPrayerSpec.maghrib);
      final fatihas = maghrib.where((s) => s.kind == GuidedKind.fatiha);
      expect(fatihas.map((s) => s.aloud), [true, true, false]);
      final dhuhr = buildGuidedSequence(GuidedPrayerSpec.dhuhr);
      expect(
        dhuhr.where((s) => s.aloud != null).every((s) => s.aloud == false),
        isTrue,
      );
    });
  });

  test('progression : aller-retour JSON', () {
    const p = LearnProgress(
      completedLessons: {'wudu', 'before'},
      guidedCount: {PrayerName.fajr: 3},
    );
    final back = LearnProgress.fromJson(
      jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>,
    );
    expect(back.completedLessons, {'wudu', 'before'});
    expect(back.guidedCount[PrayerName.fajr], 3);
  });
}
