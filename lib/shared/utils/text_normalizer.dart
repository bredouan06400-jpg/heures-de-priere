/// Normalisation du texte pour la recherche de villes et de pays.
///
/// IMPORTANT : doit rester identique à `normalize()` dans
/// `tool/build_cities_db.py`, qui prépare la colonne `search` de la base.
library;

const Map<String, String> _latinMap = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a', //
  'ă': 'a', 'ą': 'a', 'ç': 'c', 'ć': 'c', 'ĉ': 'c', 'ċ': 'c', 'č': 'c', //
  'ď': 'd', 'đ': 'd', 'ð': 'd', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ē': 'e', 'ĕ': 'e', 'ė': 'e', 'ę': 'e', 'ě': 'e', 'ĝ': 'g', 'ğ': 'g', //
  'ġ': 'g', 'ģ': 'g', 'ĥ': 'h', 'ħ': 'h', 'ì': 'i', 'í': 'i', 'î': 'i', //
  'ï': 'i', 'ĩ': 'i', 'ī': 'i', 'ĭ': 'i', 'į': 'i', 'ı': 'i', 'ĵ': 'j', //
  'ķ': 'k', 'ĺ': 'l', 'ļ': 'l', 'ľ': 'l', 'ŀ': 'l', 'ł': 'l', 'ñ': 'n', //
  'ń': 'n', 'ņ': 'n', 'ň': 'n', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', //
  'ö': 'o', 'ø': 'o', 'ō': 'o', 'ŏ': 'o', 'ő': 'o', 'ŕ': 'r', 'ŗ': 'r', //
  'ř': 'r', 'ś': 's', 'ŝ': 's', 'ş': 's', 'š': 's', 'ș': 's', 'ţ': 't', //
  'ť': 't', 'ŧ': 't', 'ț': 't', 'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
  'ũ': 'u', 'ū': 'u', 'ŭ': 'u', 'ů': 'u', 'ű': 'u', 'ų': 'u', 'ŵ': 'w', //
  'ý': 'y', 'ÿ': 'y', 'ŷ': 'y', 'ź': 'z', 'ż': 'z', 'ž': 'z', 'æ': 'ae', //
  'œ': 'oe', 'ß': 'ss', 'þ': 'th',
};

/// Diacritiques arabes (tashkil) et alef suscrit.
final RegExp _tashkil = RegExp('[ً-ٰٟ]');

/// Tout ce qui n'est ni lettre latine de base, ni chiffre, ni lettre arabe.
final RegExp _nonSearch = RegExp('[^a-z0-9ء-ي]+');

/// Met le texte en minuscules, retire les accents et le tashkil,
/// unifie les variantes de l'alef, du ta marbuta et de l'alef maqsura,
/// et remplace la ponctuation par des espaces simples.
String normalizeForSearch(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_latinMap[char] ?? char);
  }
  final text = buffer
      .toString()
      .replaceAll(_tashkil, '')
      // NFKD (côté Python) décompose ces lettres hamzées : on fait pareil.
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ئ', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(_nonSearch, ' ');
  return text.trim().replaceAll(RegExp(' +'), ' ');
}
