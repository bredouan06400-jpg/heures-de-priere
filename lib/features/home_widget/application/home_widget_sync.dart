import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../location/application/location_controller.dart';
import '../../location/domain/place.dart';
import '../../notifications/application/notification_controller.dart'
    show notificationLanguageProvider;
import '../../prayer_times/application/prayer_providers.dart';
import '../../prayer_times/domain/prayer_settings.dart';
import '../data/home_widget_gateway.dart';
import '../domain/widget_snapshot.dart';

/// Ce dont dépend le widget : lieu, réglages effectifs et langue.
class WidgetInput {
  const WidgetInput(this.place, this.settings, this.languageCode);

  final Place? place;
  final PrayerSettings settings;
  final String languageCode;
}

final widgetInputProvider = Provider<WidgetInput>(
  (ref) => WidgetInput(
    ref.watch(currentPlaceProvider),
    ref.watch(effectivePrayerSettingsProvider),
    ref.watch(notificationLanguageProvider),
  ),
);

final homeWidgetGatewayProvider = Provider<HomeWidgetGateway>(
  (ref) => const PluginHomeWidgetGateway(),
);

/// Met à jour le widget (au lancement, au retour dans l'application et à
/// chaque changement de lieu, de réglage ou de langue).
class HomeWidgetSync {
  HomeWidgetSync(this._gateway);

  final HomeWidgetGateway _gateway;
  Future<void> _last = Future.value();

  Future<void> sync(WidgetInput input) =>
      _last = _last.then((_) => _run(input));

  Future<void> _run(WidgetInput input) async {
    try {
      final place = input.place;
      if (place == null) {
        await _gateway.clear();
        return;
      }
      final now = DateTime.now();
      await publishWidget(
        _gateway,
        place: place,
        settings: input.settings,
        languageCode: input.languageCode,
        now: now,
      );
    } on Object catch (e) {
      // Pas de widget sur cette plateforme (tests, bureau) : sans gravité.
      debugPrint('Mise à jour du widget impossible : $e');
    }
  }
}

/// Calcule et publie les données (application ou tâche de fond).
Future<void> publishWidget(
  HomeWidgetGateway gateway, {
  required Place place,
  required PrayerSettings settings,
  required String languageCode,
  required DateTime now,
}) {
  final snapshot = buildWidgetSnapshot(
    place: place,
    settings: settings,
    languageCode: languageCode,
    now: now,
  );
  return gateway.publish(snapshot, widgetUpdateTimes(snapshot, now));
}

final homeWidgetSyncProvider = Provider<HomeWidgetSync>(
  (ref) => HomeWidgetSync(ref.watch(homeWidgetGatewayProvider)),
);
