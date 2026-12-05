import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/key_value_store.dart';
import '../../../shared/locale_resolution.dart';
import '../../location/application/location_controller.dart';
import '../../prayer_times/application/prayer_providers.dart';
import '../../prayer_times/domain/prayer_settings.dart';
import '../../settings/application/app_settings_controller.dart';
import '../data/notification_gateway.dart';
import '../domain/alert_planner.dart';
import '../domain/notification_settings.dart';
import 'background_tasks.dart';
import 'notification_job.dart';

class NotificationSettingsController extends Notifier<NotificationSettings> {
  static const storageKey = 'notification_settings';

  @override
  NotificationSettings build() {
    final json = ref.read(keyValueStoreProvider).getJson(storageKey);
    return json == null
        ? const NotificationSettings()
        : NotificationSettings.fromJson(json);
  }

  Future<void> update(
    NotificationSettings Function(NotificationSettings) change,
  ) async {
    state = change(state);
    await ref.read(keyValueStoreProvider).setJson(storageKey, state.toJson());
  }

  Future<void> setPrayerEnabled(PrayerName p, bool value) =>
      update((s) => s.copyWith(enabled: {...s.enabled, p: value}));

  Future<void> setSound(PrayerName p, AlertSound sound) =>
      update((s) => s.copyWith(sounds: {...s.sounds, p: sound.id}));
}

final notificationSettingsProvider =
    NotifierProvider<NotificationSettingsController, NotificationSettings>(
      NotificationSettingsController.new,
    );

/// Langue des notifications : la même que celle de l'interface.
final notificationLanguageProvider = Provider<String>(
  (ref) => resolveLanguageCode(
    ref.watch(appSettingsProvider.select((s) => s.languageCode)),
    PlatformDispatcher.instance.locales,
  ),
);

/// Données de programmation ; change dès qu'un réglage utile change.
final notificationJobInputProvider = Provider<NotificationJobInput?>((ref) {
  final place = ref.watch(currentPlaceProvider);
  if (place == null) return null;
  return NotificationJobInput(
    place: place,
    prayerSettings: ref.watch(effectivePrayerSettingsProvider),
    notificationSettings: ref.watch(notificationSettingsProvider),
    languageCode: ref.watch(notificationLanguageProvider),
  );
});

final notificationGatewayProvider = Provider<NotificationGateway>(
  (ref) => LocalNotificationGateway(),
);

final backgroundReschedulerProvider = Provider<BackgroundRescheduler>(
  (ref) => const BackgroundRescheduler(),
);

/// Synchronise les notifications programmées avec les réglages.
///
/// Appelé à l'ouverture, au retour dans l'application et à chaque changement
/// de réglage ; la tâche de fond prend le relais quand l'application reste
/// fermée (indispensable sur iOS, limité à 64 notifications en attente).
class NotificationSync {
  NotificationSync(this._gateway, this._rescheduler);

  final NotificationGateway _gateway;
  final BackgroundRescheduler _rescheduler;
  Future<void> _last = Future.value();

  /// Les appels sont exécutés l'un après l'autre (jamais en parallèle).
  Future<void> sync(NotificationJobInput? input) =>
      _last = _last.then((_) => _run(input));

  Future<void> _run(NotificationJobInput? input) async {
    try {
      if (input == null || !input.notificationSettings.masterEnabled) {
        await _gateway.cancelAll();
        await _rescheduler.cancel();
        return;
      }
      await runNotificationJob(
        input,
        _gateway,
        now: DateTime.now(),
        isIOS: defaultTargetPlatform == TargetPlatform.iOS,
      );
      await _rescheduler.register(input);
    } on Object catch (e) {
      // Un échec (autorisation retirée, plateforme indisponible) ne doit
      // jamais bloquer l'application ; on réessaiera à la prochaine ouverture.
      debugPrint('Programmation des notifications impossible : $e');
    }
  }
}

final notificationSyncProvider = Provider<NotificationSync>(
  (ref) => NotificationSync(
    ref.watch(notificationGatewayProvider),
    ref.watch(backgroundReschedulerProvider),
  ),
);

/// Réexport pour les écrans.
const notificationTestId = testNotificationId;
