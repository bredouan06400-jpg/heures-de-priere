/// Notifications « application fermée » de la version web (Web Push).
///
/// Le navigateur s'abonne auprès de son service de push (Apple, Google,
/// Mozilla…) ; l'application envoie ensuite à notre serveur (Cloudflare) la
/// liste de ses prochaines alertes : heure, titre et texte, sans aucune
/// position. Le serveur envoie chaque notification à l'heure prévue, même
/// quand l'application est fermée.
library;

/// État des notifications « application fermée » sur cet appareil.
enum PushStatus {
  /// Aucun serveur de notifications configuré pour cette version.
  notConfigured,

  /// Navigateur sans Web Push.
  unsupported,

  /// iPhone : l'application doit d'abord être ajoutée à l'écran d'accueil.
  needsHomeScreen,

  /// Notifications refusées dans les réglages.
  denied,

  /// Possible, mais pas encore activé sur cet appareil.
  inactive,

  /// Abonné : les alertes arrivent même application fermée.
  active,

  /// Serveur injoignable lors de la dernière tentative.
  error,
}

/// Une alerte telle qu'envoyée au serveur.
class PushAlert {
  const PushAlert({required this.at, required this.title, required this.body});

  final DateTime at;
  final String title;
  final String body;

  Map<String, Object> toJson() => {
    't': at.millisecondsSinceEpoch,
    'title': title,
    'body': body,
  };
}

/// Accès au Web Push du navigateur et au serveur de notifications.
abstract class PushClient {
  /// État actuel (sans rien demander à l'utilisateur).
  Future<PushStatus> status();

  /// Demande l'autorisation et abonne l'appareil. À appeler depuis un
  /// toucher de l'utilisateur (exigence de Safari).
  Future<PushStatus> subscribe();

  /// Remplace les alertes enregistrées sur le serveur (si abonné).
  Future<PushStatus> sync(List<PushAlert> alerts);

  /// Ouvertures de l'application depuis une notification : l'interface
  /// propose alors d'écouter l'Adhan (le navigateur interdit de le lancer
  /// sans un toucher).
  Stream<void> get openedFromNotification;
}
