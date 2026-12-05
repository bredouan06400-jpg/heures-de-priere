/// Réglages des notifications de prière.
library;

import '../../prayer_times/domain/prayer_settings.dart';

/// Un son de notification.
///
/// Un Adhan sous licence libre est fourni ([AlertSounds.adhan]) ; pour en
/// ajouter d'autres, voir le README, « Ajouter un Adhan ».
/// Un son n'est proposé à l'utilisateur que si [bundled] est vrai.
class AlertSound {
  const AlertSound({
    required this.id,
    required this.fileBase,
    required this.bundled,
    this.isAdhan = false,
  });

  /// Identifiant stable, enregistré dans les réglages.
  final String id;

  /// Nom du fichier sans extension :
  /// - Android : `android/app/src/main/res/raw/<fileBase>.wav|mp3|ogg`
  /// - iOS : `ios/Runner/<fileBase>.wav|caf|aiff` (30 s maximum, limite iOS).
  /// null pour le son système et le mode silencieux.
  final String? fileBase;

  /// Vrai si le fichier audio est présent dans l'application.
  final bool bundled;
  final bool isAdhan;
}

abstract final class AlertSounds {
  /// Son par défaut du téléphone.
  static const system = AlertSound(id: 'system', fileBase: null, bundled: true);

  /// Bip court généré pour l'application (libre de droits).
  static const beep = AlertSound(id: 'beep', fileBase: 'beep', bundled: true);

  /// Notification affichée sans son.
  static const silent = AlertSound(id: 'silent', fileBase: null, bundled: true);

  /// Adhan fourni avec l'application : enregistrement d'Atcovi, Wikimedia
  /// Commons, licence CC BY-SA 4.0 (voir assets/audio/ADHAN-LICENSE.txt).
  /// Android : res/raw/adhan.mp3 ; web : assets/audio/adhan.mp3. iOS natif :
  /// ajouter une version de 30 s au plus nommée adhan.wav (README).
  static const adhan = AlertSound(
    id: 'adhan',
    fileBase: 'adhan',
    bundled: true,
    isAdhan: true,
  );

  /// Autres Adhans : passer `bundled` à true après avoir ajouté les fichiers.
  static const adhanMakkah = AlertSound(
    id: 'adhan_makkah',
    fileBase: 'adhan_makkah',
    bundled: false,
    isAdhan: true,
  );
  static const adhanMadinah = AlertSound(
    id: 'adhan_madinah',
    fileBase: 'adhan_madinah',
    bundled: false,
    isAdhan: true,
  );
  static const adhanFajr = AlertSound(
    id: 'adhan_fajr',
    fileBase: 'adhan_fajr',
    bundled: false,
    isAdhan: true,
  );

  static const all = [
    adhan,
    adhanMakkah,
    adhanMadinah,
    adhanFajr,
    beep,
    system,
    silent,
  ];

  /// Sons réellement disponibles dans cette version de l'application.
  static List<AlertSound> get available => [
    for (final s in all)
      if (s.bundled) s,
  ];

  /// Son par défaut : premier Adhan disponible, sinon le bip.
  static AlertSound get defaultSound =>
      available.firstWhere((s) => s.isAdhan, orElse: () => beep);

  /// Retrouve un son ; si le fichier n'est plus fourni, repli sur le défaut.
  static AlertSound byId(String? id) =>
      available.firstWhere((s) => s.id == id, orElse: () => defaultSound);
}

class NotificationSettings {
  const NotificationSettings({
    this.enabled = const {
      PrayerName.fajr: true,
      PrayerName.dhuhr: true,
      PrayerName.asr: true,
      PrayerName.maghrib: true,
      PrayerName.isha: true,
    },
    this.sounds = const {},
    this.reminderMinutes = 0,
    this.bypassDnd = false,
    this.masterEnabled = false,
  });

  factory NotificationSettings.fromJson(Map<String, Object?> json) {
    final enabled = (json['enabled'] as Map<String, Object?>?) ?? const {};
    final sounds = (json['sounds'] as Map<String, Object?>?) ?? const {};
    return NotificationSettings(
      masterEnabled: (json['masterEnabled'] as bool?) ?? false,
      enabled: {
        for (final p in PrayerName.values)
          if (enabled[p.name] == true) p: true,
      },
      sounds: {
        for (final p in PrayerName.values)
          if (sounds[p.name] is String) p: sounds[p.name]! as String,
      },
      reminderMinutes: (json['reminderMinutes'] as int?) ?? 0,
      bypassDnd: (json['bypassDnd'] as bool?) ?? false,
    );
  }

  /// Interrupteur général (désactivé tant que l'utilisateur ne l'a pas activé,
  /// pour ne demander l'autorisation qu'à ce moment-là).
  final bool masterEnabled;

  /// Notifications activées, prière par prière (Shourouq compris, en option).
  final Map<PrayerName, bool> enabled;

  /// Identifiant du son choisi par prière (sinon le son par défaut).
  final Map<PrayerName, String> sounds;

  /// Rappel X minutes avant la prière (0 = pas de rappel).
  final int reminderMinutes;

  /// Android : jouer l'alerte même en mode « Ne pas déranger ».
  final bool bypassDnd;

  static const reminderChoices = [0, 5, 10, 15, 20, 30, 45, 60];

  bool isEnabled(PrayerName p) => masterEnabled && (enabled[p] ?? false);

  AlertSound soundFor(PrayerName p) => AlertSounds.byId(sounds[p]);

  NotificationSettings copyWith({
    bool? masterEnabled,
    Map<PrayerName, bool>? enabled,
    Map<PrayerName, String>? sounds,
    int? reminderMinutes,
    bool? bypassDnd,
  }) => NotificationSettings(
    masterEnabled: masterEnabled ?? this.masterEnabled,
    enabled: enabled ?? this.enabled,
    sounds: sounds ?? this.sounds,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    bypassDnd: bypassDnd ?? this.bypassDnd,
  );

  Map<String, Object?> toJson() => {
    'masterEnabled': masterEnabled,
    'enabled': {for (final e in enabled.entries) e.key.name: e.value},
    'sounds': {for (final e in sounds.entries) e.key.name: e.value},
    'reminderMinutes': reminderMinutes,
    'bypassDnd': bypassDnd,
  };
}
