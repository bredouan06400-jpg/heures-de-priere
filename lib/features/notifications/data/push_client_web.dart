import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'push_client.dart';

/// Client Web Push du navigateur ; null si aucun serveur n'est configuré.
PushClient? createPushClient(String serverUrl) =>
    serverUrl.isEmpty ? null : _WebPushClient(serverUrl);

class _WebPushClient implements PushClient {
  _WebPushClient(String serverUrl)
    : _server = serverUrl.endsWith('/')
          ? serverUrl.substring(0, serverUrl.length - 1)
          : serverUrl {
    // Ouverture par un toucher sur la notification (application fermée) :
    // le service worker ajoute « ?adhan=1 » à l'adresse.
    if (Uri.base.queryParameters['adhan'] == '1') {
      _opened.add(null);
      // Un rechargement de la page ne doit pas reproposer l'Adhan.
      web.window.history.replaceState(null, '', Uri.base.path);
    }
    // Application déjà ouverte : le service worker envoie un message.
    if (_pushSupported) {
      web.window.navigator.serviceWorker.addEventListener(
        'message',
        ((web.MessageEvent e) {
          if (e.data.dartify() == 'play-adhan') _opened.add(null);
        }).toJS,
      );
    }
  }

  final String _server;

  // Contrôleur simple (non diffusé) : l'événement reçu au démarrage est
  // gardé jusqu'à ce que l'interface l'écoute.
  final _opened = StreamController<void>();

  @override
  Stream<void> get openedFromNotification => _opened.stream;

  static bool get _pushSupported =>
      web.window.has('PushManager') &&
      web.window.navigator.has('serviceWorker') &&
      web.window.has('Notification');

  static bool get _isIOS {
    final ua = web.window.navigator.userAgent;
    return ua.contains('iPhone') ||
        ua.contains('iPad') ||
        ua.contains('iPod') ||
        (ua.contains('Macintosh') && web.window.navigator.maxTouchPoints > 1);
  }

  static bool get _standalone =>
      web.window.matchMedia('(display-mode: standalone)').matches ||
      web.window.navigator.getProperty<JSAny?>('standalone'.toJS)?.dartify() ==
          true;

  Future<web.PushSubscription?> _current() async {
    final registration = await web.window.navigator.serviceWorker.ready.toDart;
    return registration.pushManager.getSubscription().toDart;
  }

  @override
  Future<PushStatus> status() async {
    if (!_pushSupported) {
      // Safari sur iPhone n'offre le push qu'aux applications ajoutées à
      // l'écran d'accueil (iOS 16.4 ou plus récent).
      return _isIOS && !_standalone
          ? PushStatus.needsHomeScreen
          : PushStatus.unsupported;
    }
    if (web.Notification.permission == 'denied') return PushStatus.denied;
    try {
      return await _current() == null ? PushStatus.inactive : PushStatus.active;
    } on Object {
      return PushStatus.error;
    }
  }

  /// Demande l'autorisation. Selon les versions de Safari, seul un
  /// « touchend » compte comme geste : on redemande donc aussi à la fin du
  /// toucher en cours.
  Future<String> _askPermission() {
    final current = web.Notification.permission;
    if (current != 'default') return Future.value(current);
    final done = Completer<String>();
    void ask() {
      web.Notification.requestPermission().toDart.then((s) {
        final value = s.toDart;
        if (value != 'default' && !done.isCompleted) done.complete(value);
      }, onError: (Object _) {});
    }

    ask();
    late final JSFunction onTouchEnd;
    onTouchEnd = ((web.Event _) {
      web.document.removeEventListener('touchend', onTouchEnd, true.toJS);
      ask();
    }).toJS;
    web.document.addEventListener('touchend', onTouchEnd, true.toJS);
    return done.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => web.Notification.permission,
    );
  }

  @override
  Future<PushStatus> subscribe() async {
    // Aucune attente avant la demande d'autorisation : Safari ne l'accepte
    // que dans le prolongement direct du toucher.
    if (!_pushSupported || web.Notification.permission == 'denied') {
      return status();
    }
    final permission = await _askPermission();
    if (permission == 'denied') return PushStatus.denied;
    if (permission != 'granted') return PushStatus.inactive;
    try {
      if (await _current() != null) return PushStatus.active;
      final key = await _get('/vapid-public-key');
      final keyBytes = _b64urlDecode((jsonDecode(key) as Map)['key'] as String);
      final registration =
          await web.window.navigator.serviceWorker.ready.toDart;
      await registration.pushManager
          .subscribe(
            web.PushSubscriptionOptionsInit(
              userVisibleOnly: true,
              applicationServerKey: keyBytes.toJS,
            ),
          )
          .toDart;
      return PushStatus.active;
    } on Object {
      return PushStatus.error;
    }
  }

  @override
  Future<PushStatus> sync(List<PushAlert> alerts) async {
    if (!_pushSupported || web.Notification.permission != 'granted') {
      return status();
    }
    try {
      final subscription = await _current();
      if (subscription == null) return PushStatus.inactive;
      await _post('/subscribe', {
        'subscription': subscription.toJSON().dartify(),
        'alerts': [for (final a in alerts) a.toJson()],
      });
      return PushStatus.active;
    } on Object {
      return PushStatus.error;
    }
  }

  Future<String> _get(String path) async {
    final response = await web.window.fetch('$_server$path'.toJS).toDart;
    if (!response.ok) throw StateError('HTTP ${response.status}');
    return (await response.text().toDart).toDart;
  }

  Future<void> _post(String path, Object body) async {
    final headers = web.Headers()..set('Content-Type', 'application/json');
    final response = await web.window
        .fetch(
          '$_server$path'.toJS,
          web.RequestInit(
            method: 'POST',
            headers: headers,
            body: jsonEncode(body).toJS,
          ),
        )
        .toDart;
    if (!response.ok) throw StateError('HTTP ${response.status}');
  }

  static Uint8List _b64urlDecode(String text) =>
      base64Url.decode(base64Url.normalize(text));
}
