import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/notification_settings.dart';

/// Une notification prête à être affichée ou programmée.
class AlertRequest {
  const AlertRequest({
    required this.id,
    required this.title,
    required this.body,
    required this.sound,
    required this.isReminder,
    this.when,
    this.bypassDnd = false,
  });

  final int id;

  /// null = afficher tout de suite.
  final tz.TZDateTime? when;
  final String title;
  final String body;
  final AlertSound sound;
  final bool isReminder;
  final bool bypassDnd;
}

/// Accès au système de notifications (remplaçable dans les tests).
abstract class NotificationGateway {
  /// Annule toutes les notifications programmées puis programme [alerts].
  Future<void> replaceAll(List<AlertRequest> alerts);
  Future<void> showNow(AlertRequest alert);
  Future<void> cancelAll();

  Future<NotificationPermissions> permissions();
  Future<bool> requestNotifications();
  Future<void> requestExactAlarms();
  Future<void> requestDndAccess();
  Future<void> requestBatteryUnrestricted();
}

/// État des autorisations utiles aux notifications.
class NotificationPermissions {
  const NotificationPermissions({
    required this.notifications,
    required this.exactAlarms,
    required this.batteryUnrestricted,
    required this.dndAccess,
  });

  final bool notifications;

  /// Android 12+ : alarmes exactes (sinon les alertes peuvent être retardées).
  final bool exactAlarms;

  /// Android : l'optimisation de la batterie peut retarder les alertes.
  final bool batteryUnrestricted;

  /// Android : accès au mode « Ne pas déranger ».
  final bool dndAccess;
}

/// Implémentation avec flutter_local_notifications.
///
/// Android fixe le son d'un canal à sa création : on crée donc un canal par
/// son (et par mode « Ne pas déranger »). Les identifiants de canal portent un
/// numéro de version à incrémenter si leurs réglages changent.
class LocalNotificationGateway implements NotificationGateway {
  LocalNotificationGateway([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Les autorisations iOS sont demandées au moment où l'utilisateur
        // active les notifications, pas au démarrage.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _initialized = true;
  }

  static String channelId(AlertSound sound, {required bool bypassDnd}) =>
      'prayer_${sound.id}${bypassDnd ? '_dnd' : ''}_v1';

  NotificationDetails _details(AlertRequest a) {
    final silent = a.sound.id == AlertSounds.silent.id;
    final file = a.sound.fileBase;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId(a.sound, bypassDnd: a.bypassDnd),
        // Nom visible dans les réglages Android du téléphone.
        'Prière : ${a.sound.id}',
        importance: silent ? Importance.low : Importance.high,
        priority: silent ? Priority.low : Priority.high,
        category: AndroidNotificationCategory.alarm,
        playSound: !silent,
        sound: file == null ? null : RawResourceAndroidNotificationSound(file),
        // Les Adhans sont joués comme une alarme (volume des alarmes).
        audioAttributesUsage: a.sound.isAdhan
            ? AudioAttributesUsage.alarm
            : AudioAttributesUsage.notification,
        channelBypassDnd: a.bypassDnd,
        visibility: NotificationVisibility.public,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentSound: !silent,
        // iOS : fichier dans le bundle, 30 secondes au maximum.
        sound: file == null ? null : '$file.wav',
      ),
    );
  }

  @override
  Future<void> replaceAll(List<AlertRequest> alerts) async {
    await ensureInitialized();
    await _plugin.cancelAllPendingNotifications();
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    for (final a in alerts) {
      final when = a.when;
      if (when == null) continue;
      await _plugin.zonedSchedule(
        id: a.id,
        scheduledDate: when,
        title: a.title,
        body: a.body,
        notificationDetails: _details(a),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> showNow(AlertRequest alert) async {
    await ensureInitialized();
    await _plugin.show(
      id: alert.id,
      title: alert.title,
      body: alert.body,
      notificationDetails: _details(alert),
    );
  }

  @override
  Future<void> cancelAll() async {
    await ensureInitialized();
    await _plugin.cancelAllPendingNotifications();
  }

  // --- Autorisations ---

  @override
  Future<NotificationPermissions> permissions() async {
    await ensureInitialized();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _android;
      return NotificationPermissions(
        notifications: await android?.areNotificationsEnabled() ?? false,
        exactAlarms: await android?.canScheduleExactNotifications() ?? false,
        batteryUnrestricted:
            await Permission.ignoreBatteryOptimizations.isGranted,
        dndAccess: await android?.hasNotificationPolicyAccess() ?? false,
      );
    }
    final ios = await _ios?.checkPermissions();
    return NotificationPermissions(
      notifications: ios?.isEnabled ?? false,
      exactAlarms: true,
      batteryUnrestricted: true,
      dndAccess: true,
    );
  }

  @override
  Future<bool> requestNotifications() async {
    await ensureInitialized();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(
          alert: true,
          sound: true,
          badge: false,
        ) ??
        false;
  }

  @override
  Future<void> requestExactAlarms() async =>
      _android?.requestExactAlarmsPermission();

  @override
  Future<void> requestDndAccess() async =>
      _android?.requestNotificationPolicyAccess();

  @override
  Future<void> requestBatteryUnrestricted() async =>
      Permission.ignoreBatteryOptimizations.request();
}
