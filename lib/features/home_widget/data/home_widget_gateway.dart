import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// Clé partagée avec le code natif (Kotlin et Swift).
const widgetDataKey = 'prayer_widget';

/// Classe Android du widget et « kind » WidgetKit côté iOS.
const androidWidgetProvider =
    'com.heuresdepriere.heures_de_priere.PrayerWidgetProvider';
const iosWidgetKind = 'PrayerWidget';

/// Groupe d'applications iOS partagé entre l'application et l'extension
/// WidgetKit (à créer dans Xcode, voir le README).
const iosAppGroupId = 'group.com.heuresdepriere.heuresDePriere';

/// Accès aux widgets d'écran d'accueil (remplaçable dans les tests).
abstract class HomeWidgetGateway {
  /// Enregistre les données, redessine le widget et programme ses mises à
  /// jour aux heures de prière ([updateTimes], Android seulement : iOS les
  /// déduit des données via sa « timeline »).
  Future<void> publish(
    Map<String, Object?> snapshot,
    List<DateTime> updateTimes,
  );

  /// Efface les données (aucun lieu choisi).
  Future<void> clear();
}

class PluginHomeWidgetGateway implements HomeWidgetGateway {
  const PluginHomeWidgetGateway();

  static bool _groupSet = false;

  Future<void> _ensureGroup() async {
    if (_groupSet || defaultTargetPlatform != TargetPlatform.iOS) return;
    await HomeWidget.setAppGroupId(iosAppGroupId);
    _groupSet = true;
  }

  Future<void> _redraw() => HomeWidget.updateWidget(
    qualifiedAndroidName: androidWidgetProvider,
    iOSName: iosWidgetKind,
  );

  @override
  Future<void> publish(
    Map<String, Object?> snapshot,
    List<DateTime> updateTimes,
  ) async {
    await _ensureGroup();
    await HomeWidget.saveWidgetData<String>(
      widgetDataKey,
      jsonEncode(snapshot),
    );
    await _redraw();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await HomeWidget.scheduleWidgetUpdates(
        updateTimes,
        qualifiedAndroidName: androidWidgetProvider,
      );
    }
  }

  @override
  Future<void> clear() async {
    await _ensureGroup();
    await HomeWidget.saveWidgetData<String>(widgetDataKey, null);
    await _redraw();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await HomeWidget.cancelScheduledWidgetUpdates(
        qualifiedAndroidName: androidWidgetProvider,
      );
    }
  }
}
