import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../domain/compass_math.dart';
import 'heading_service.dart';

/// Boussole du navigateur (aperçu web installé sur le téléphone).
///
/// - Safari (iOS) : événement `deviceorientation` et ses champs propres
///   `webkitCompassHeading` (cap en degrés depuis le nord magnétique) et
///   `webkitCompassAccuracy` (précision en degrés). L'accès doit être
///   autorisé par l'utilisateur, à la suite d'un toucher.
/// - Chrome (Android) : événement `deviceorientationabsolute`, dont l'angle
///   `alpha` est mesuré par rapport au nord (cap = 360° − alpha).
///
/// Sans aucune mesure au bout de quelques secondes (ordinateur sans capteur),
/// le flux signale l'absence de boussole et l'écran propose la carte.

JSObject? get _orientationEvent =>
    globalContext['DeviceOrientationEvent'] as JSObject?;

/// Vrai si le navigateur exige une autorisation (Safari iOS 13 et plus).
bool compassNeedsPermission() {
  final doe = _orientationEvent;
  return doe != null && doe.has('requestPermission');
}

/// Demande l'accès aux capteurs d'orientation ; renvoie « granted » ou
/// « denied ». À appeler directement depuis le geste de l'utilisateur.
Future<String> requestCompassPermission() {
  final doe = _orientationEvent;
  if (doe == null || !doe.has('requestPermission')) {
    return Future.value('granted');
  }
  final done = Completer<String>();
  void ask() {
    doe.callMethod<JSPromise<JSString>>('requestPermission'.toJS).toDart.then(
      (s) {
        if (!done.isCompleted) done.complete(s.toDart);
      },
      // Refus « pas de geste utilisateur » : on réessaie au touchend.
      onError: (Object _) {},
    );
  }

  ask();
  // Selon les versions de Safari, seul l'événement « touchend » compte comme
  // geste : on redemande donc à la fin du toucher en cours.
  late final JSFunction onTouchEnd;
  onTouchEnd = ((web.Event _) {
    web.document.removeEventListener('touchend', onTouchEnd, true.toJS);
    ask();
  }).toJS;
  web.document.addEventListener('touchend', onTouchEnd, true.toJS);
  return done.future;
}

/// Champs propres à Safari.
extension type _SafariOrientation(JSObject _) implements JSObject {
  external JSNumber? get webkitCompassHeading;
  external JSNumber? get webkitCompassAccuracy;
}

Stream<CompassReading> browserHeadings() {
  late final StreamController<CompassReading> controller;
  JSFunction? onOrientation;
  JSFunction? onAbsolute;
  Timer? noData;
  var received = false;

  void emit(double magneticHeading, CompassAccuracy accuracy) {
    received = true;
    if (!controller.isClosed) {
      controller.add(
        CompassReading(
          magneticHeading: (magneticHeading % 360 + 360) % 360,
          accuracy: accuracy,
        ),
      );
    }
  }

  /// Angle de l'écran (0 en portrait) : le cap suit le haut de l'écran.
  double screenAngle() => web.window.screen.orientation.angle.toDouble();

  void stop() {
    noData?.cancel();
    if (onOrientation != null) {
      web.window.removeEventListener('deviceorientation', onOrientation);
    }
    if (onAbsolute != null) {
      web.window.removeEventListener('deviceorientationabsolute', onAbsolute);
    }
  }

  controller = StreamController<CompassReading>(
    onListen: () {
      onOrientation = ((web.DeviceOrientationEvent e) {
        final safari = _SafariOrientation(e);
        final heading = safari.webkitCompassHeading?.toDartDouble;
        if (heading != null) {
          emit(
            heading,
            accuracyFromDegrees(safari.webkitCompassAccuracy?.toDartDouble),
          );
        } else if (e.absolute && e.alpha != null) {
          emit(360 - e.alpha! + screenAngle(), CompassAccuracy.unknown);
        }
      }).toJS;
      onAbsolute = ((web.DeviceOrientationEvent e) {
        final alpha = e.alpha;
        if (alpha != null) {
          emit(360 - alpha + screenAngle(), CompassAccuracy.unknown);
        }
      }).toJS;
      web.window.addEventListener('deviceorientation', onOrientation);
      web.window.addEventListener('deviceorientationabsolute', onAbsolute);
      noData = Timer(const Duration(seconds: 4), () {
        if (!received && !controller.isClosed) {
          controller.addError(const CompassUnavailableException());
        }
      });
    },
    onCancel: () {
      stop();
      return controller.close();
    },
  );
  return controller.stream;
}
