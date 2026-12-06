import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../domain/notification_settings.dart';
import 'in_app_alert_gateway.dart';

/// Sons et notifications du navigateur (aperçu web).
///
/// Safari (iOS) n'autorise un son qu'après un geste de l'utilisateur : au
/// premier toucher dans l'application, on « déverrouille » l'élément audio en
/// le lançant sans volume. Il peut ensuite jouer l'Adhan à l'heure prévue,
/// tant que l'application reste ouverte.
class BrowserAlertPlayer implements AlertPlayer {
  BrowserAlertPlayer() {
    late final JSFunction unlock;
    unlock = ((web.Event _) {
      web.document.removeEventListener('touchend', unlock, true.toJS);
      web.document.removeEventListener('click', unlock, true.toJS);
      // Ce même toucher vient peut-être de lancer l'Adhan : ne pas le couper.
      if (!_audio.paused) return;
      _audio
        ..src = _beepUrl
        ..muted = true;
      _audio.play().toDart.then(
        (_) {
          _audio
            ..pause()
            ..muted = false;
        },
        onError: (Object _) {
          _audio.muted = false;
        },
      );
    }).toJS;
    web.document.addEventListener('touchend', unlock, true.toJS);
    web.document.addEventListener('click', unlock, true.toJS);
  }

  // Les ressources Flutter sont servies sous « assets/ » (adresse relative
  // à la page, donc compatible avec le sous-dossier GitHub Pages).
  static const _adhanUrl = 'assets/assets/audio/adhan.mp3';
  static const _beepUrl = 'assets/assets/audio/beep.wav';

  final web.HTMLAudioElement _audio = web.HTMLAudioElement();

  @override
  Future<bool> play(AlertSound sound) async {
    if (sound.id == AlertSounds.silent.id) return true;
    _audio
      ..muted = false
      ..src = sound.isAdhan ? _adhanUrl : _beepUrl
      ..currentTime = 0;
    try {
      await _audio.play().toDart;
      return true;
    } on Object {
      // Son refusé (aucun toucher depuis l'ouverture) : l'alerte reste
      // affichée à l'écran.
      return false;
    }
  }

  @override
  void stop() {
    _audio
      ..pause()
      ..currentTime = 0;
  }

  @override
  Future<void> requestSystemNotifications() async {
    if (!_notificationsSupported) return;
    if (web.Notification.permission == 'default') {
      await web.Notification.requestPermission().toDart;
    }
  }

  @override
  void showSystemNotification(String title, String body) {
    // Application visible : l'alerte s'affiche déjà à l'écran.
    if (web.document.visibilityState == 'visible') return;
    if (!_notificationsSupported || web.Notification.permission != 'granted') {
      return;
    }
    // Passer par le service worker : seule méthode acceptée sur Android et
    // dans les applications installées sur iPhone.
    web.window.navigator.serviceWorker.ready.toDart.then((registration) {
      registration.showNotification(
        title,
        web.NotificationOptions(
          body: body,
          icon: 'icons/Icon-192.png',
          tag: 'prayer',
        ),
      );
    }, onError: (Object _) {});
  }

  static bool get _notificationsSupported => web.window.has('Notification');
}
