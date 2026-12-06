import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/features/notifications/data/in_app_alert_gateway.dart';
import 'package:heures_de_priere/features/notifications/data/notification_gateway.dart';
import 'package:heures_de_priere/features/notifications/data/push_client.dart';
import 'package:heures_de_priere/features/notifications/domain/notification_settings.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Lecteur factice : enregistre les sons joués.
class _FakePlayer implements AlertPlayer {
  final played = <String>[];
  final shown = <String>[];
  int stops = 0;

  @override
  Future<bool> play(AlertSound sound) async {
    played.add(sound.id);
    return true;
  }
  @override
  void stop() => stops++;
  @override
  Future<void> requestSystemNotifications() async {}
  @override
  void showSystemNotification(String title, String body) => shown.add(title);
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  late DateTime now;
  late _FakePlayer player;
  late InAppAlertGateway gateway;

  AlertRequest alert(int id, DateTime when, {AlertSound? sound}) =>
      AlertRequest(
        id: id,
        when: tz.TZDateTime.from(when, tz.UTC),
        title: 'Dhohr',
        body: 'Heure de la prière',
        sound: sound ?? AlertSounds.adhan,
        isReminder: false,
      );

  setUp(() {
    now = DateTime.utc(2026, 12, 5, 12, 0);
    player = _FakePlayer();
    gateway = InAppAlertGateway(
      player,
      now: () => now,
      tick: const Duration(days: 1), // vérifications déclenchées à la main
    );
  });

  tearDown(() => gateway.dispose());

  test('L’Adhan est joué une seule fois, à l’heure de la prière', () async {
    final fired = <AlertRequest>[];
    gateway.fired.listen(fired.add);
    await gateway.replaceAll([alert(1, DateTime.utc(2026, 12, 5, 12, 40))]);

    gateway.check();
    expect(player.played, isEmpty);

    now = DateTime.utc(2026, 12, 5, 12, 40, 1);
    gateway.check();
    gateway.check();
    await Future<void>.delayed(Duration.zero);
    expect(player.played, ['adhan']);
    expect(fired, hasLength(1));
  });

  test('Application rouverte trop tard : rien ne sonne', () async {
    now = DateTime.utc(2026, 12, 5, 12, 45);
    await gateway.replaceAll([alert(1, DateTime.utc(2026, 12, 5, 12, 40))]);
    expect(player.played, isEmpty);
  });

  test('Petit retard (moins de 2 minutes) : l’alerte est jouée', () async {
    now = DateTime.utc(2026, 12, 5, 12, 41);
    await gateway.replaceAll([alert(1, DateTime.utc(2026, 12, 5, 12, 40))]);
    expect(player.played, ['adhan']);
  });

  test('Annulation : plus d’alerte et le son s’arrête', () async {
    await gateway.replaceAll([alert(1, DateTime.utc(2026, 12, 5, 12, 40))]);
    await gateway.cancelAll();
    now = DateTime.utc(2026, 12, 5, 12, 40, 1);
    gateway.check();
    expect(player.played, isEmpty);
    expect(player.stops, 1);
  });

  test('Test du son : joué immédiatement', () async {
    await gateway.showNow(alert(99, now, sound: AlertSounds.beep));
    expect(player.played, ['beep']);
  });

  test('Aucune autorisation système n’est bloquante', () async {
    final p = await gateway.permissions();
    expect(p.notifications, isTrue);
    expect(await gateway.requestNotifications(), isTrue);
  });

  test('L’Adhan fourni est le son par défaut', () {
    expect(AlertSounds.defaultSound.id, 'adhan');
    expect(AlertSounds.available.first.isAdhan, isTrue);
  });

  group('Notifications application fermée (serveur)', () {
    late _FakePush push;

    setUp(() {
      push = _FakePush();
      addTearDown(push.opened.close);
      gateway = InAppAlertGateway(
        player,
        push: push,
        now: () => now,
        tick: const Duration(days: 1),
      );
    });

    test('Les alertes prévues sont envoyées au serveur', () async {
      final when = DateTime.utc(2026, 12, 5, 12, 40);
      await gateway.replaceAll([alert(1, when)]);
      await pumpEventQueue();
      expect(push.synced.last, hasLength(1));
      final sent = push.synced.last.single.toJson();
      expect(sent['t'], when.millisecondsSinceEpoch);
      expect(sent['title'], 'Dhohr');
      expect(sent['body'], 'Heure de la prière');
    });

    test('Désactiver garde l’abonnement mais vide la liste', () async {
      await gateway.replaceAll([alert(1, DateTime.utc(2026, 12, 5, 13))]);
      await gateway.cancelAll();
      await pumpEventQueue();
      expect(push.synced.last, isEmpty);
    });

    test('Activer abonne l’appareil puis envoie les alertes', () async {
      push.state = PushStatus.inactive;
      await gateway.replaceAll([alert(1, DateTime.utc(2026, 12, 5, 13))]);
      await pumpEventQueue();
      final before = push.synced.length;
      expect(await gateway.requestNotifications(), isTrue);
      expect(push.subscribed, 1);
      expect(push.synced.length, before + 1);
      expect(await gateway.pushStatus(), PushStatus.active);
    });

    test('Serveur injoignable : état « erreur » affiché', () async {
      push.failSync = true;
      await gateway.replaceAll([alert(1, DateTime.utc(2026, 12, 5, 13))]);
      await pumpEventQueue();
      expect(await gateway.pushStatus(), PushStatus.error);
    });

    test('Sans serveur configuré', () async {
      final plain = InAppAlertGateway(player);
      expect(await plain.pushStatus(), PushStatus.notConfigured);
      expect(await plain.enablePush(), PushStatus.notConfigured);
      plain.dispose();
    });

    test('Ouverture depuis une notification : l’Adhan est proposé', () async {
      final opened = <void>[];
      gateway.openedFromNotification.listen(opened.add);
      push.opened.add(null);
      await pumpEventQueue();
      expect(opened, hasLength(1));
      await gateway.playAdhan();
      expect(player.played, ['adhan']);
    });
  });
}

/// Client push factice.
class _FakePush implements PushClient {
  PushStatus state = PushStatus.active;
  bool failSync = false;
  int subscribed = 0;
  final synced = <List<PushAlert>>[];
  // Fermé par addTearDown dans le groupe de tests.
  // ignore: close_sinks
  final opened = StreamController<void>.broadcast();

  @override
  Future<PushStatus> status() async => state;

  @override
  Future<PushStatus> subscribe() async {
    subscribed++;
    return state = PushStatus.active;
  }

  @override
  Future<PushStatus> sync(List<PushAlert> alerts) async {
    synced.add(alerts);
    if (failSync) return PushStatus.error;
    return state == PushStatus.active ? PushStatus.active : state;
  }

  @override
  Stream<void> get openedFromNotification => opened.stream;
}
