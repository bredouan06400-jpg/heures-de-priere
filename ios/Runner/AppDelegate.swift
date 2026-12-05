import CoreLocation
import Flutter
import UIKit
import UserNotifications
import flutter_local_notifications
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Gardé en mémoire tant que l'application tourne.
  private var headingHandler: HeadingStreamHandler?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Afficher les notifications de prière même quand l'application est
    // au premier plan.
    UNUserNotificationCenter.current().delegate = self

    // La tâche de fond (reprogrammation des jours suivants, limite iOS de
    // 64 notifications) tourne dans un moteur Flutter séparé : on y
    // enregistre aussi les plugins.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    // Identifiant déclaré dans Info.plist (BGTaskSchedulerPermittedIdentifiers)
    // et dans background_tasks.dart. iOS décide seul du moment d'exécution ;
    // 12 h au plus tôt entre deux passages.
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: "com.heuresdepriere.reschedule",
      earliestBeginInSeconds: NSNumber(value: 12 * 60 * 60)
    )
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Canal du cap de la boussole (Qibla).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "HeadingStreamHandler") {
      let handler = HeadingStreamHandler()
      let channel = FlutterEventChannel(
        name: "heures_de_priere/heading",
        binaryMessenger: registrar.messenger()
      )
      channel.setStreamHandler(handler)
      headingHandler = handler
    }
  }
}

/// Cap magnétique fourni par iOS (CLLocationManager), déjà calibré par le
/// système, avec sa précision en degrés. Aucune autorisation de localisation
/// n'est nécessaire pour le cap. La déclinaison est corrigée côté Dart (WMM).
final class HeadingStreamHandler: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var sink: FlutterEventSink?

  override init() {
    super.init()
    manager.delegate = self
    manager.headingFilter = 1
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    guard CLLocationManager.headingAvailable() else {
      return FlutterError(code: "NO_SENSOR", message: "Aucun capteur de boussole", details: nil)
    }
    sink = events
    manager.headingOrientation = .portrait
    manager.startUpdatingHeading()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    manager.stopUpdatingHeading()
    sink = nil
    return nil
  }

  func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
    // Le champ brut (x, y, z) d'iOS n'est pas compensé : on ne l'envoie pas,
    // la précision fournie par le système suffit à détecter un problème.
    sink?([
      "platform": "ios",
      "heading": newHeading.magneticHeading,
      "accuracy": newHeading.headingAccuracy,
    ])
  }

  /// Laisse iOS afficher son propre écran de calibration si nécessaire.
  func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
    return true
  }
}
