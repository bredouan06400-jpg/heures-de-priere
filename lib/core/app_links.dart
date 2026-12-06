/// Adresse publique de l'application web (GitHub Pages), partagée par QR code.
const webAppUrl = 'https://bredouan06400-jpg.github.io/heures-de-priere/';

/// Serveur de notifications « application fermée » (Cloudflare Worker),
/// fourni à la compilation web : --dart-define=PUSH_SERVER_URL=https://…
/// Vide : les alertes ne sonnent que dans l'application ouverte.
const pushServerUrl = String.fromEnvironment('PUSH_SERVER_URL');
