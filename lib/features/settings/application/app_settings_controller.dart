import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/key_value_store.dart';

/// Réglages d'apparence et de langue.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.languageCode,
    this.textScale = 1.0,
  });

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
    themeMode: ThemeMode.values.firstWhere(
      (m) => m.name == json['themeMode'],
      orElse: () => ThemeMode.system,
    ),
    languageCode: json['languageCode'] as String?,
    textScale: (json['textScale'] as num?)?.toDouble() ?? 1.0,
  );

  final ThemeMode themeMode;

  /// null = langue du téléphone.
  final String? languageCode;

  /// Agrandissement du texte propre à l'application, cumulé avec celui du
  /// système (accessibilité).
  final double textScale;

  static const supportedLanguages = ['fr', 'ar', 'en'];
  static const textScales = [1.0, 1.15, 1.3];

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? Function()? languageCode,
    double? textScale,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    languageCode: languageCode == null ? this.languageCode : languageCode(),
    textScale: textScale ?? this.textScale,
  );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'languageCode': languageCode,
    'textScale': textScale,
  };
}

class AppSettingsController extends Notifier<AppSettings> {
  static const storageKey = 'app_settings';

  @override
  AppSettings build() {
    final json = ref.read(keyValueStoreProvider).getJson(storageKey);
    return json == null ? const AppSettings() : AppSettings.fromJson(json);
  }

  Future<void> _save(AppSettings s) async {
    state = s;
    await ref.read(keyValueStoreProvider).setJson(storageKey, s.toJson());
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _save(state.copyWith(themeMode: mode));

  Future<void> setLanguage(String? code) =>
      _save(state.copyWith(languageCode: () => code));

  Future<void> setTextScale(double scale) =>
      _save(state.copyWith(textScale: scale));
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );
