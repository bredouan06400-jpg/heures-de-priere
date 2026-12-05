/// Modèle du contenu « Apprendre la prière ».
///
/// Le contenu est séparé en deux fichiers JSON (voir `assets/learn/`) :
/// - `common.json` : structure, postures, textes arabes des invocations et
///   sources, identiques dans toutes les langues ;
/// - `<langue>.json` : titres, explications et traductions.
///
/// Ainsi un relecteur vérifie les sources et l'arabe une seule fois, et un
/// traducteur ne peut pas les modifier par erreur.
library;

/// Position du corps, illustrée par un pictogramme.
enum Posture { none, standing, takbir, bowing, prostrating, sitting, salam }

/// Recueils cités comme sources.
enum SourceKind { quran, bukhari, muslim, abudawud, consensus }

/// Une référence : `quran:1:1-7`, `bukhari:757`, `consensus`...
class SourceRef {
  const SourceRef(this.kind, this.reference);

  /// Lève une [FormatException] si la référence est mal écrite.
  factory SourceRef.parse(String raw) {
    final i = raw.indexOf(':');
    final kindName = i < 0 ? raw : raw.substring(0, i);
    final ref = i < 0 ? '' : raw.substring(i + 1);
    final kind = SourceKind.values.where((k) => k.name == kindName);
    if (kind.isEmpty) throw FormatException('Source inconnue : $raw');
    final valid = switch (kind.first) {
      SourceKind.consensus => ref.isEmpty,
      // Sourate:verset ou sourate:premier-dernier.
      SourceKind.quran => RegExp(r'^\d{1,3}:\d{1,3}(-\d{1,3})?$').hasMatch(ref),
      _ => RegExp(r'^\d{1,5}$').hasMatch(ref),
    };
    if (!valid) throw FormatException('Référence mal formée : $raw');
    return SourceRef(kind.first, ref);
  }

  final SourceKind kind;
  final String reference;
}

class Recitation {
  const Recitation({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.sources,
  });

  final String id;
  final String title;
  final String arabic;
  final String transliteration;

  /// Vide en arabe (le texte original suffit).
  final String translation;
  final List<SourceRef> sources;
}

class LessonStep {
  const LessonStep({
    required this.id,
    required this.title,
    required this.text,
    required this.posture,
    required this.recitations,
    required this.sources,
  });

  final String id;
  final String title;
  final String text;
  final Posture posture;
  final List<Recitation> recitations;
  final List<SourceRef> sources;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.icon,
    required this.title,
    required this.summary,
    required this.steps,
  });

  final String id;
  final String icon;
  final String title;
  final String summary;
  final List<LessonStep> steps;
}

/// Texte et illustration d'une étape de la prière guidée.
class GuidedStepInfo {
  const GuidedStepInfo({
    required this.kind,
    required this.title,
    required this.text,
    required this.posture,
    required this.recitations,
    required this.sources,
  });

  final String kind;
  final String title;
  final String text;
  final Posture posture;
  final List<Recitation> recitations;
  final List<SourceRef> sources;
}

class LearnContent {
  const LearnContent({
    required this.contentVersion,
    required this.reviewed,
    required this.disclaimer,
    required this.lessons,
    required this.recitations,
    required this.guided,
  });

  /// Assemble la structure commune et les textes d'une langue.
  ///
  /// Toute incohérence (texte manquant, invocation inconnue, source mal
  /// écrite) lève une [FormatException] : le test de validation du contenu
  /// les détecte avant la publication.
  factory LearnContent.parse(
    Map<String, Object?> common,
    Map<String, Object?> localized,
  ) {
    Map<String, Object?> section(Map<String, Object?> json, String key) =>
        (json[key] as Map<String, Object?>?) ??
        (throw FormatException('Section manquante : $key'));

    Map<String, Object?> entry(
      Map<String, Object?> json,
      String id,
      String where,
    ) =>
        (json[id] as Map<String, Object?>?) ??
        (throw FormatException('Texte manquant : $where.$id'));

    String text(Map<String, Object?> json, String key, String where) {
      final v = json[key];
      if (v is! String) throw FormatException('Champ manquant : $where.$key');
      return v;
    }

    List<SourceRef> sources(Map<String, Object?> json, String where) {
      final raw = json['sources'] as List<Object?>?;
      if (raw == null || raw.isEmpty) {
        throw FormatException('Aucune source : $where');
      }
      return [for (final s in raw) SourceRef.parse(s! as String)];
    }

    Posture posture(Map<String, Object?> json, String where) {
      final name = json['posture'] as String? ?? 'none';
      return Posture.values.firstWhere(
        (p) => p.name == name,
        orElse: () => throw FormatException('Posture inconnue : $where'),
      );
    }

    // Invocations.
    final commonRec = section(common, 'recitations');
    final localRec = section(localized, 'recitations');
    final recitations = <String, Recitation>{
      for (final MapEntry(key: id, value: raw) in commonRec.entries)
        id: () {
          final c = raw! as Map<String, Object?>;
          final l = entry(localRec, id, 'recitations');
          return Recitation(
            id: id,
            title: text(l, 'title', 'recitations.$id'),
            arabic: text(c, 'arabic', 'recitations.$id'),
            transliteration: text(c, 'transliteration', 'recitations.$id'),
            translation: text(l, 'translation', 'recitations.$id'),
            sources: sources(c, 'recitations.$id'),
          );
        }(),
    };

    List<Recitation> recitationList(Map<String, Object?> json, String where) =>
        [
          for (final id in (json['recitations'] as List<Object?>?) ?? const [])
            recitations[id] ??
                (throw FormatException('Invocation inconnue : $where.$id')),
        ];

    // Leçons.
    final localLessons = section(localized, 'lessons');
    final localSteps = section(localized, 'steps');
    final lessons = [
      for (final raw in (common['lessons'] as List<Object?>?) ?? const [])
        () {
          final c = raw! as Map<String, Object?>;
          final id = text(c, 'id', 'lessons');
          final l = entry(localLessons, id, 'lessons');
          return Lesson(
            id: id,
            icon: text(c, 'icon', 'lessons.$id'),
            title: text(l, 'title', 'lessons.$id'),
            summary: text(l, 'summary', 'lessons.$id'),
            steps: [
              for (final s in c['steps']! as List<Object?>)
                () {
                  final cs = s! as Map<String, Object?>;
                  final sid = text(cs, 'id', 'steps');
                  final ls = entry(localSteps, sid, 'steps');
                  return LessonStep(
                    id: sid,
                    title: text(ls, 'title', 'steps.$sid'),
                    text: text(ls, 'text', 'steps.$sid'),
                    posture: posture(cs, 'steps.$sid'),
                    recitations: recitationList(cs, 'steps.$sid'),
                    sources: sources(cs, 'steps.$sid'),
                  );
                }(),
            ],
          );
        }(),
    ];

    // Prière guidée.
    final commonGuided = section(common, 'guided');
    final localGuided = section(localized, 'guided');
    final guided = <String, GuidedStepInfo>{
      for (final MapEntry(key: kind, value: raw) in commonGuided.entries)
        kind: () {
          final c = raw! as Map<String, Object?>;
          final l = entry(localGuided, kind, 'guided');
          return GuidedStepInfo(
            kind: kind,
            title: text(l, 'title', 'guided.$kind'),
            text: text(l, 'text', 'guided.$kind'),
            posture: posture(c, 'guided.$kind'),
            recitations: recitationList(c, 'guided.$kind'),
            sources: sources(c, 'guided.$kind'),
          );
        }(),
    };

    return LearnContent(
      contentVersion: (common['contentVersion'] as int?) ?? 0,
      reviewed: (common['reviewed'] as bool?) ?? false,
      disclaimer: text(localized, 'disclaimer', 'racine'),
      lessons: lessons,
      recitations: recitations,
      guided: guided,
    );
  }

  final int contentVersion;

  /// Faux tant qu'une personne qualifiée n'a pas relu le contenu : un
  /// bandeau le signale alors dans l'application.
  final bool reviewed;
  final String disclaimer;
  final List<Lesson> lessons;
  final Map<String, Recitation> recitations;
  final Map<String, GuidedStepInfo> guided;

  Lesson? lesson(String id) {
    for (final l in lessons) {
      if (l.id == id) return l;
    }
    return null;
  }
}
