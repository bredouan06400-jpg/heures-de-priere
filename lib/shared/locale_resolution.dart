import 'dart:ui';

/// Langues de l'interface.
const supportedLanguageCodes = ['fr', 'ar', 'en'];

/// Langue utilisée : celle choisie dans les réglages, sinon la première
/// langue du téléphone prise en charge, sinon l'anglais.
///
/// Partagé par l'interface et la tâche de fond des notifications, pour que
/// les deux parlent toujours la même langue.
String resolveLanguageCode(String? chosen, List<Locale> deviceLocales) {
  if (chosen != null && supportedLanguageCodes.contains(chosen)) return chosen;
  for (final l in deviceLocales) {
    if (supportedLanguageCodes.contains(l.languageCode)) return l.languageCode;
  }
  return 'en';
}
