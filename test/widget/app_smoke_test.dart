import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heures_de_priere/app.dart';
import 'package:heures_de_priere/core/app_links.dart';
import 'package:heures_de_priere/core/storage/key_value_store.dart';
import 'package:heures_de_priere/features/home_widget/application/home_widget_sync.dart';
import 'package:heures_de_priere/features/learn/application/learn_providers.dart';
import 'package:heures_de_priere/features/location/application/location_controller.dart';
import 'package:heures_de_priere/features/location/domain/place.dart';
import 'package:heures_de_priere/features/notifications/application/notification_controller.dart';
import 'package:heures_de_priere/features/prayer_times/application/calendar_export.dart';
import 'package:heures_de_priere/features/qibla/data/heading_service.dart';
import 'package:heures_de_priere/features/qibla/domain/compass_math.dart';
import 'package:heures_de_priere/features/settings/application/app_settings_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import '../helpers/fake_home_widget.dart';
import '../helpers/fake_notifications.dart';
import '../helpers/fake_pdf_output.dart';

/// Capteur de cap simulé.
class _FakeHeading implements HeadingSource {
  // Fermé à la fin de chaque test qui l'utilise.
  // ignore: close_sinks
  final controller = StreamController<CompassReading>.broadcast();

  @override
  Stream<CompassReading> readings() => controller.stream;
}

const _paris = Place(
  id: 2988507,
  name: 'Paris',
  nameFr: 'Paris',
  nameAr: 'باريس',
  countryCode: 'FR',
  latitude: 48.8566,
  longitude: 2.3522,
  timeZone: 'Europe/Paris',
);

/// Notifications simulées du dernier lancement.
late FakeGateway _gateway;
late FakeRescheduler _rescheduler;
late FakePdfOutput _pdf;
late FakeHomeWidget _homeWidget;

Future<(_FakeHeading, InMemoryKeyValueStore)> _pumpApp(
  WidgetTester tester, {
  String? language,
  bool withPlace = true,
  double textScale = 1.0,
}) async {
  // Écran de téléphone (360 × 780 points logiques).
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final store = InMemoryKeyValueStore();
  if (withPlace) {
    await store.setJson(
      LocationController.storageKey,
      const LocationState(current: _paris, favorites: [_paris]).toJson(),
    );
  }
  if (language != null) {
    await store.setJson(
      AppSettingsController.storageKey,
      AppSettings(languageCode: language, textScale: textScale).toJson(),
    );
  }
  final heading = _FakeHeading();
  _gateway = FakeGateway();
  _rescheduler = FakeRescheduler();
  _pdf = FakePdfOutput();
  _homeWidget = FakeHomeWidget();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        headingSourceProvider.overrideWithValue(heading),
        notificationGatewayProvider.overrideWithValue(_gateway),
        backgroundReschedulerProvider.overrideWithValue(_rescheduler),
        // Lecture synchrone : les entrées-sorties réelles ne progressent pas
        // dans le temps simulé des tests (pumpAndSettle ne finirait jamais).
        pdfOutputProvider.overrideWithValue(_pdf),
        homeWidgetGatewayProvider.overrideWithValue(_homeWidget),
        pdfFontLoaderProvider.overrideWithValue(
          (path) async => ByteData.sublistView(File(path).readAsBytesSync()),
        ),
        learnAssetLoaderProvider.overrideWithValue(
          (path) async => File(path).readAsStringSync(),
        ),
      ],
      child: const PrayerApp(),
    ),
  );
  await tester.pump();
  return (heading, store);
}

/// Démonte l'application (arrête l'horloge et les flux).
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  testWidgets('Premier lancement : écran d\'accueil', (tester) async {
    await _pumpApp(tester, language: 'fr', withPlace: false);
    expect(find.text('Me localiser automatiquement'), findsOneWidget);
    expect(find.text('Choisir manuellement'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('Horaires : six moments et compte à rebours', (tester) async {
    await _pumpApp(tester, language: 'fr');
    for (final name in [
      'Fajr',
      'Shourouq',
      'Dhohr',
      'Asr',
      'Maghrib',
      'Icha',
    ]) {
      expect(find.text(name), findsWidgets, reason: name);
    }
    expect(find.textContaining(' dans'), findsOneWidget);
    // Le widget d'écran d'accueil reçoit la semaine dès l'ouverture.
    expect(_homeWidget.snapshot?['place'], 'Paris');
    expect(find.text('Paris'), findsWidgets);
    // Méthode automatique pour la France : UOIF (bas de la liste).
    await tester.scrollUntilVisible(find.textContaining('UOIF'), 200);
    expect(find.textContaining('UOIF'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('Arabe : interface de droite à gauche', (tester) async {
    await _pumpApp(tester, language: 'ar');
    expect(find.text('الفجر'), findsOneWidget);
    expect(find.text('باريس'), findsWidgets);
    final context = tester.element(find.text('الفجر'));
    expect(Directionality.of(context), TextDirection.rtl);
    await _unmount(tester);
  });

  testWidgets('Qibla : boussole, alignement et alerte de calibration', (
    tester,
  ) async {
    final (heading, _) = await _pumpApp(tester, language: 'fr');
    await tester.tap(find.text('Qibla'));
    await tester.pump();
    expect(find.textContaining('depuis le nord'), findsOneWidget);
    expect(find.textContaining('km de La Mecque'), findsOneWidget);

    // Depuis Paris, la Qibla est à ~119° du nord vrai ; la déclinaison y est
    // d'environ +2°. On simule un téléphone tourné vers le nord magnétique.
    heading.controller.add(
      const CompassReading(
        magneticHeading: 0,
        accuracy: CompassAccuracy.high,
        fieldMicroTesla: 47,
      ),
    );
    await tester.pump();
    expect(find.textContaining('vers la droite'), findsOneWidget);

    // Puis tourné vers la Qibla (cap magnétique ≈ 119 − déclinaison) :
    // on envoie plusieurs mesures pour laisser converger le lissage.
    for (var i = 0; i < 60; i++) {
      heading.controller.add(
        const CompassReading(
          magneticHeading: 117,
          accuracy: CompassAccuracy.high,
          fieldMicroTesla: 47,
        ),
      );
      await tester.pump(const Duration(milliseconds: 40));
    }
    expect(find.text('Vous êtes face à la Qibla'), findsOneWidget);

    // Perturbation magnétique : alerte et bouton de calibration.
    heading.controller.add(
      const CompassReading(
        magneticHeading: 117,
        accuracy: CompassAccuracy.high,
        fieldMicroTesla: 150,
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Perturbation magnétique'), findsOneWidget);
    await tester.tap(find.text('Calibrer').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Calibrer la boussole'), findsOneWidget);

    await heading.controller.close();
    await _unmount(tester);
  });

  testWidgets("Partager : QR code et lien de l'application", (tester) async {
    await _pumpApp(tester, language: 'fr');
    await tester.tap(find.text('Partager'));
    await tester.pumpAndSettle();
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(webAppUrl), findsOneWidget);
    expect(find.text('Copier le lien'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('Qibla : sans capteur, la carte est proposée', (tester) async {
    final (heading, _) = await _pumpApp(tester, language: 'fr');
    await tester.tap(find.text('Qibla'));
    await tester.pump();
    heading.controller.addError(const CompassUnavailableException());
    await tester.pump();
    expect(find.textContaining('Aucun capteur de boussole'), findsOneWidget);
    expect(find.text('Voir sur la carte'), findsWidgets);
    await heading.controller.close();
    await _unmount(tester);
  });

  testWidgets('Réglages : changement de thème et de méthode', (tester) async {
    final (_, store) = await _pumpApp(tester, language: 'fr');
    await tester.tap(find.text('Réglages'));
    await tester.pump();
    expect(find.text('Automatique : UOIF (France, 12°)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Sombre'), 200);
    await tester.ensureVisible(find.text('Sombre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sombre'));
    await tester.pump();
    expect(
      store.getJson(AppSettingsController.storageKey)!['themeMode'],
      'dark',
    );

    await tester.scrollUntilVisible(find.text('Méthode de calcul'), -200);
    await tester.ensureVisible(find.text('Méthode de calcul'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Méthode de calcul'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ligue islamique mondiale'));
    await tester.pumpAndSettle();
    expect(find.text('Ligue islamique mondiale'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('Accessibilité : arabe et très grand texte sans débordement', (
    tester,
  ) async {
    final (heading, _) = await _pumpApp(tester, language: 'ar', textScale: 1.3);
    // Horaires.
    expect(find.text('الفجر'), findsOneWidget);
    // Calendrier du mois.
    await tester.tap(find.byTooltip('تقويم الشهر'));
    await tester.pumpAndSettle();
    expect(find.text('اليوم'), findsOneWidget);
    Navigator.of(tester.element(find.text('اليوم'))).pop();
    await tester.pumpAndSettle();
    // Qibla.
    await tester.tap(find.text('القبلة'));
    await tester.pump();
    heading.controller.add(
      const CompassReading(
        magneticHeading: 40,
        accuracy: CompassAccuracy.low,
        fieldMicroTesla: 47,
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('دقة البوصلة ضعيفة'), findsOneWidget);
    // Réglages.
    await tester.tap(find.text('الإعدادات'));
    await tester.pump();
    expect(find.text('طريقة الحساب'), findsOneWidget);
    await heading.controller.close();
    await _unmount(tester);
  });

  testWidgets('Notifications : activation, programmation et test du son', (
    tester,
  ) async {
    await _pumpApp(tester, language: 'fr');
    await tester.pumpAndSettle();
    // Désactivées par défaut : rien n'est programmé.
    expect(_gateway.cancelCount, greaterThan(0));
    expect(_rescheduler.registered, isNull);

    await tester.tap(find.byTooltip('Notifications et Adhan'));
    await tester.pumpAndSettle();
    expect(find.text('Activer les notifications'), findsOneWidget);
    await tester.tap(find.text('Activer les notifications'));
    await tester.pumpAndSettle();

    // Alertes de la semaine programmées et tâche de fond déclarée.
    expect(_gateway.scheduled, isNotEmpty);
    expect(_rescheduler.registered?.notificationSettings.masterEnabled, isTrue);
    expect(find.text('Fajr'), findsOneWidget);

    // Désactiver Icha : la programmation est refaite sans elle.
    await tester.scrollUntilVisible(find.text('Icha'), 200);
    await tester.tap(find.text('Icha'));
    await tester.pumpAndSettle();
    expect(_gateway.scheduled!.any((a) => a.title.startsWith('Icha')), isFalse);

    // Bouton de test : notification immédiate avec le son choisi.
    // Icha étant désactivée, le dernier bouton visible est celui de Maghrib.
    await tester.tap(find.byTooltip('Tester la notification').last);
    await tester.pumpAndSettle();
    expect(_gateway.shown, hasLength(1));
    expect(_gateway.shown.single.sound.id, 'adhan');
    await _unmount(tester);
  });

  testWidgets('Apprendre : leçon des ablutions et prière guidée', (
    tester,
  ) async {
    await _pumpApp(tester, language: 'fr');
    await tester.tap(find.text('Apprendre'));
    await tester.pumpAndSettle();
    expect(find.text('0 leçon(s) terminée(s) sur 4'), findsOneWidget);
    expect(find.textContaining('attente de relecture'), findsOneWidget);

    // Leçon complète, avec les boutons (sans balayage).
    await tester.tap(find.text('Les ablutions (wudu)'));
    await tester.pumpAndSettle();
    expect(find.text('Étape 1 sur 9'), findsOneWidget);
    expect(find.text('بِسْمِ اللَّهِ'), findsOneWidget);
    expect(find.textContaining('Sunan Abi Dawud'), findsWidgets);
    for (var i = 0; i < 8; i++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Étape 9 sur 9'), findsOneWidget);
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(find.text('1 leçon(s) terminée(s) sur 4'), findsOneWidget);
    expect(find.bySemanticsLabel('Leçon terminée'), findsOneWidget);

    // Prière guidée de Fajr : 2 rak'at, 20 étapes.
    await tester.scrollUntilVisible(find.text('Fajr'), 200);
    await tester.tap(find.text('Fajr'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Rak'a 1 sur 2"), findsOneWidget);
    expect(find.bySemanticsLabel('Debout'), findsOneWidget);
    for (var i = 0; i < 19; i++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining("Rak'a 2 sur 2"), findsOneWidget);
    expect(find.text('Salam'), findsOneWidget);
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('Faite 1 fois'), 200);
    expect(find.textContaining('Faite 1 fois'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('Apprendre en arabe : contenu arabe sans traduction', (
    tester,
  ) async {
    await _pumpApp(tester, language: 'ar', textScale: 1.3);
    await tester.tap(find.text('تعلّم'));
    await tester.pumpAndSettle();
    // Centrer la leçon (sinon elle peut rester sous la barre d'onglets).
    await tester.scrollUntilVisible(find.text('الصلاة خطوة بخطوة'), 200);
    Scrollable.ensureVisible(
      tester.element(find.text('الصلاة خطوة بخطوة')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('الصلاة خطوة بخطوة'));
    await tester.pumpAndSettle();
    expect(find.text('تكبيرة الإحرام'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('اللَّهُ أَكْبَرُ'),
      200,
      // Défilement vertical de la page (et non le PageView horizontal).
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
    expect(find.text('اللَّهُ أَكْبَرُ'), findsOneWidget);
    // Pas de transcription latine en arabe.
    expect(find.text('Allahu akbar'), findsNothing);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('Calendrier : export PDF partagé', (tester) async {
    await _pumpApp(tester, language: 'fr');
    await tester.tap(find.byTooltip('Calendrier du mois'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Exporter en PDF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Partager ou enregistrer'));
    await tester.pumpAndSettle();
    expect(_pdf.action, 'share');
    expect(_pdf.name, matches(RegExp(r'^horaires-paris-\d{4}-\d{2}\.pdf$')));
    expect(String.fromCharCodes(_pdf.bytes!.take(5)), '%PDF-');
    await _unmount(tester);
  });
}
