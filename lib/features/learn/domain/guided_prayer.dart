import '../../prayer_times/domain/prayer_settings.dart';

/// Une prière obligatoire et sa structure.
class GuidedPrayerSpec {
  const GuidedPrayerSpec(this.prayer, this.rakaat, this.aloudRakaat);

  final PrayerName prayer;
  final int rakaat;

  /// Nombre de premières rak'at où la récitation se fait à voix haute.
  final int aloudRakaat;

  static const fajr = GuidedPrayerSpec(PrayerName.fajr, 2, 2);
  static const dhuhr = GuidedPrayerSpec(PrayerName.dhuhr, 4, 0);
  static const asr = GuidedPrayerSpec(PrayerName.asr, 4, 0);
  static const maghrib = GuidedPrayerSpec(PrayerName.maghrib, 3, 2);
  static const isha = GuidedPrayerSpec(PrayerName.isha, 4, 2);

  static const all = [fajr, dhuhr, asr, maghrib, isha];

  static GuidedPrayerSpec? of(PrayerName p) {
    for (final s in all) {
      if (s.prayer == p) return s;
    }
    return null;
  }
}

/// Étapes de la prière guidée (clés de la section `guided` du contenu).
abstract final class GuidedKind {
  static const intention = 'intention';
  static const takbir = 'takbir';
  static const opening = 'opening';
  static const fatiha = 'fatiha';
  static const surah = 'surah';
  static const ruku = 'ruku';
  static const itidal = 'itidal';
  static const sujud = 'sujud';
  static const jalsa = 'jalsa';
  static const rise = 'rise';
  static const tashahhudMiddle = 'tashahhud_middle';
  static const tashahhudFinal = 'tashahhud_final';
  static const salam = 'salam';

  static const all = [
    intention,
    takbir,
    opening,
    fatiha,
    surah,
    ruku,
    itidal,
    sujud,
    jalsa,
    rise,
    tashahhudMiddle,
    tashahhudFinal,
    salam,
  ];
}

class GuidedStep {
  const GuidedStep(this.kind, this.rakaa, {this.aloud});

  final String kind;

  /// Numéro de la rak'a (à partir de 1).
  final int rakaa;

  /// Pour les récitations du Coran : à voix haute (true) ou basse (false).
  final bool? aloud;
}

/// Déroulé complet d'une prière, rak'a par rak'a.
///
/// - Première rak'a : intention, takbir d'ouverture, invocation d'ouverture.
/// - Fatiha dans chaque rak'a, autre sourate dans les deux premières.
/// - Inclinaison, redressement, deux prosternations séparées par l'assise.
/// - Premier tashahhud après la 2e rak'a d'une prière de 3 ou 4 rak'at ;
///   tashahhud final, prière sur le Prophète et salam à la dernière.
List<GuidedStep> buildGuidedSequence(GuidedPrayerSpec spec) {
  final steps = <GuidedStep>[];
  for (var r = 1; r <= spec.rakaat; r++) {
    final aloud = r <= spec.aloudRakaat;
    if (r == 1) {
      steps
        ..add(GuidedStep(GuidedKind.intention, r))
        ..add(GuidedStep(GuidedKind.takbir, r))
        ..add(GuidedStep(GuidedKind.opening, r));
    }
    steps.add(GuidedStep(GuidedKind.fatiha, r, aloud: aloud));
    if (r <= 2) steps.add(GuidedStep(GuidedKind.surah, r, aloud: aloud));
    steps
      ..add(GuidedStep(GuidedKind.ruku, r))
      ..add(GuidedStep(GuidedKind.itidal, r))
      ..add(GuidedStep(GuidedKind.sujud, r))
      ..add(GuidedStep(GuidedKind.jalsa, r))
      ..add(GuidedStep(GuidedKind.sujud, r));
    if (r == spec.rakaat) {
      steps
        ..add(GuidedStep(GuidedKind.tashahhudFinal, r))
        ..add(GuidedStep(GuidedKind.salam, r));
    } else if (r == 2) {
      steps
        ..add(GuidedStep(GuidedKind.tashahhudMiddle, r))
        ..add(GuidedStep(GuidedKind.rise, r));
    } else {
      steps.add(GuidedStep(GuidedKind.rise, r));
    }
  }
  return steps;
}
