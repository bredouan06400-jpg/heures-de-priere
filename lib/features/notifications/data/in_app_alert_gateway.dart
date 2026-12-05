import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/notification_settings.dart';
import 'notification_gateway.dart';

/// Lecture des sons et notifications système, côté plateforme (navigateur).
abstract class AlertPlayer {
  /// Joue le son de l'alerte (rien pour le mode silencieux).
  Future<void> play(AlertSound sound);

  /// Arrête le son en cours.
  void stop();

  /// Demande l'autorisation d'afficher des notifications système.
  Future<void> requestSystemNotifications();

  /// Notification système, si l'application n'est pas au premier plan.
  void showSystemNotification(String title, String body);
}

/// Alertes de prière déclenchées par l'application elle-même (aperçu web).
///
/// Un navigateur ne peut pas programmer d'alerte pour plus tard : on garde
/// donc la liste préparée par le planificateur (la même que sur mobile) et on
/// vérifie chaque seconde si une heure est arrivée. Cela ne fonctionne que
/// tant que l'application est ouverte : fermée ou en arrière-plan (surtout
/// sur iPhone), le navigateur suspend l'application et rien ne sonne.
class InAppAlertGateway implements NotificationGateway {
  InAppAlertGateway(
    this._player, {
    DateTime Function()? now,
    this.tick = const Duration(seconds: 1),
  }) : _now = now ?? DateTime.now;

  /// Au-delà de ce retard (application rouverte trop tard), on ne joue plus.
  static const lateLimit = Duration(minutes: 2);

  final AlertPlayer _player;
  final DateTime Function() _now;
  final Duration tick;

  final _fired = StreamController<AlertRequest>.broadcast();
  List<AlertRequest> _pending = const [];
  final Set<String> _done = {};
  Timer? _timer;

  /// Alertes déclenchées (affichées par l'interface).
  Stream<AlertRequest> get fired => _fired.stream;

  /// Alertes en attente (tests et diagnostic).
  List<AlertRequest> get pending => _pending;

  @override
  Future<void> replaceAll(List<AlertRequest> alerts) async {
    _pending = [
      for (final a in alerts)
        if (a.when != null) a,
    ];
    _timer ??= Timer.periodic(tick, (_) => check());
    check();
  }

  /// Déclenche les alertes dont l'heure vient d'arriver (une seule fois).
  @visibleForTesting
  void check() {
    final now = _now();
    for (final a in _pending) {
      final when = a.when!;
      final key = '${a.id}@${when.millisecondsSinceEpoch}';
      if (_done.contains(key)) continue;
      final late = now.difference(when);
      if (late.isNegative || late > lateLimit) continue;
      _done.add(key);
      _fire(a);
    }
  }

  void _fire(AlertRequest a) {
    unawaited(_player.play(a.sound));
    _player.showSystemNotification(a.title, a.body);
    _fired.add(a);
  }

  @override
  Future<void> showNow(AlertRequest alert) async => _fire(alert);

  @override
  Future<void> cancelAll() async {
    _pending = const [];
    _player.stop();
  }

  /// Arrête l'Adhan en cours (bouton « Arrêter »).
  void stopSound() => _player.stop();

  void dispose() {
    _timer?.cancel();
    _fired.close();
  }

  /// Aucune autorisation système n'est nécessaire pour jouer l'alerte
  /// dans l'application ouverte.
  @override
  Future<NotificationPermissions> permissions() async =>
      const NotificationPermissions(
        notifications: true,
        exactAlarms: true,
        batteryUnrestricted: true,
        dndAccess: true,
      );

  @override
  Future<bool> requestNotifications() async {
    try {
      await _player.requestSystemNotifications();
    } on Object {
      // Facultatif : l'alerte dans l'application fonctionne sans.
    }
    return true;
  }

  @override
  Future<void> requestExactAlarms() async {}
  @override
  Future<void> requestDndAccess() async {}
  @override
  Future<void> requestBatteryUnrestricted() async {}
}
