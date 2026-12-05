/// Réglages de calcul des heures de prière.
library;

/// Les six moments affichés. [sunrise] (Shourouq) n'est pas une prière,
/// mais marque la fin du temps de Fajr.
enum PrayerName {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  bool get isPrayer => this != PrayerName.sunrise;
}

/// Méthodes de calcul proposées.
enum CalculationMethodId {
  mwl, // Ligue islamique mondiale : 18° / 17°
  isna, // Amérique du Nord : 15° / 15°
  egypt, // Autorité égyptienne : 19,5° / 17,5°
  ummAlQura, // Umm al-Qura (La Mecque) : 18,5° / 90 min
  karachi, // Université de Karachi : 18° / 18°
  uoif, // UOIF (France) : 12° / 12°
  diyanet, // Diyanet (Turquie)
  gulf, // Région du Golfe : 18,2° / 18,2°
  kuwait, // Koweït : 18° / 17,5°
  qatar, // Qatar : 18° / 90 min
  singapore, // Singapour / Asie du Sud-Est : 20° / 18°
  moonsighting, // Moonsighting Committee (ajustements saisonniers)
  custom, // angles choisis par l'utilisateur
}

/// Madhab pour l'heure de Asr.
enum AsrMadhab {
  /// Shafi'i, Maliki, Hanbali : ombre = 1 × la hauteur de l'objet.
  standard,

  /// Hanafi : ombre = 2 × la hauteur de l'objet.
  hanafi,
}

/// Règle pour les hautes latitudes (nuits courtes, crépuscule permanent).
enum HighLatitudeRuleId {
  /// Choix automatique : règle de l'angle (ou milieu de la nuit pour les
  /// méthodes à intervalle fixe comme Umm al-Qura).
  auto,
  middleOfTheNight,
  seventhOfTheNight,
  twilightAngle,
}

class PrayerSettings {
  const PrayerSettings({
    this.method = CalculationMethodId.mwl,
    this.methodChosenByUser = false,
    this.madhab = AsrMadhab.standard,
    this.highLatitudeRule = HighLatitudeRuleId.auto,
    this.adjustments = const {},
    this.customFajrAngle = 18,
    this.customIshaAngle = 17,
    this.hijriAdjustment = 0,
  });

  factory PrayerSettings.fromJson(Map<String, Object?> json) {
    T byName<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.firstWhere((v) => v.name == name, orElse: () => fallback);
    final adj = (json['adjustments'] as Map<String, Object?>?) ?? const {};
    return PrayerSettings(
      method: byName(
        CalculationMethodId.values,
        json['method'],
        CalculationMethodId.mwl,
      ),
      methodChosenByUser: (json['methodChosenByUser'] as bool?) ?? false,
      madhab: byName(AsrMadhab.values, json['madhab'], AsrMadhab.standard),
      highLatitudeRule: byName(
        HighLatitudeRuleId.values,
        json['highLatitudeRule'],
        HighLatitudeRuleId.auto,
      ),
      adjustments: {
        for (final p in PrayerName.values)
          if (adj[p.name] is int && adj[p.name] != 0) p: adj[p.name]! as int,
      },
      customFajrAngle: (json['customFajrAngle'] as num?)?.toDouble() ?? 18,
      customIshaAngle: (json['customIshaAngle'] as num?)?.toDouble() ?? 17,
      hijriAdjustment: (json['hijriAdjustment'] as int?) ?? 0,
    );
  }

  final CalculationMethodId method;

  /// Faux tant que l'utilisateur n'a pas choisi : la méthode suit alors le pays.
  final bool methodChosenByUser;
  final AsrMadhab madhab;
  final HighLatitudeRuleId highLatitudeRule;

  /// Ajustements manuels en minutes (positifs ou négatifs), par prière.
  final Map<PrayerName, int> adjustments;

  /// Angles de la méthode personnalisée, en degrés sous l'horizon.
  final double customFajrAngle;
  final double customIshaAngle;

  /// Décalage de la date hégirienne en jours (observation locale du croissant).
  final int hijriAdjustment;

  int adjustmentFor(PrayerName prayer) => adjustments[prayer] ?? 0;

  PrayerSettings copyWith({
    CalculationMethodId? method,
    bool? methodChosenByUser,
    AsrMadhab? madhab,
    HighLatitudeRuleId? highLatitudeRule,
    Map<PrayerName, int>? adjustments,
    double? customFajrAngle,
    double? customIshaAngle,
    int? hijriAdjustment,
  }) => PrayerSettings(
    method: method ?? this.method,
    methodChosenByUser: methodChosenByUser ?? this.methodChosenByUser,
    madhab: madhab ?? this.madhab,
    highLatitudeRule: highLatitudeRule ?? this.highLatitudeRule,
    adjustments: adjustments ?? this.adjustments,
    customFajrAngle: customFajrAngle ?? this.customFajrAngle,
    customIshaAngle: customIshaAngle ?? this.customIshaAngle,
    hijriAdjustment: hijriAdjustment ?? this.hijriAdjustment,
  );

  Map<String, Object?> toJson() => {
    'method': method.name,
    'methodChosenByUser': methodChosenByUser,
    'madhab': madhab.name,
    'highLatitudeRule': highLatitudeRule.name,
    'adjustments': {for (final e in adjustments.entries) e.key.name: e.value},
    'customFajrAngle': customFajrAngle,
    'customIshaAngle': customIshaAngle,
    'hijriAdjustment': hijriAdjustment,
  };
}

/// Méthode recommandée selon le pays (code ISO 3166-1 alpha-2).
///
/// Il s'agit d'usages courants, pas d'une règle religieuse : l'utilisateur
/// peut toujours choisir la méthode de sa mosquée.
CalculationMethodId recommendedMethodForCountry(String? countryCode) {
  switch (countryCode?.toUpperCase()) {
    case 'SA' || 'YE':
      return CalculationMethodId.ummAlQura;
    case 'AE' || 'OM' || 'BH':
      return CalculationMethodId.gulf;
    case 'KW':
      return CalculationMethodId.kuwait;
    case 'QA':
      return CalculationMethodId.qatar;
    case 'EG' || 'SD' || 'LY' || 'SY' || 'LB' || 'JO' || 'PS' || 'IQ':
      return CalculationMethodId.egypt;
    case 'FR':
      return CalculationMethodId.uoif;
    case 'TR':
      return CalculationMethodId.diyanet;
    case 'PK' || 'IN' || 'BD' || 'AF':
      return CalculationMethodId.karachi;
    case 'US' || 'CA':
      return CalculationMethodId.isna;
    case 'GB' || 'IE':
      return CalculationMethodId.moonsighting;
    case 'SG' || 'MY' || 'BN' || 'ID':
      return CalculationMethodId.singapore;
    default:
      return CalculationMethodId.mwl;
  }
}
