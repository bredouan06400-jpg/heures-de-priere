import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/location/application/location_controller.dart';
import 'features/location/presentation/onboarding_screen.dart';
import 'features/settings/application/app_settings_controller.dart';
import 'l10n/generated/app_localizations.dart';
import 'shared/home_shell.dart';
import 'shared/locale_resolution.dart';

class PrayerApp extends ConsumerWidget {
  const PrayerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final hasLocation = ref.watch(
      locationControllerProvider.select((s) => s.hasLocation),
    );
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.languageCode == null
          ? null
          : Locale(settings.languageCode!),
      supportedLocales: AppLocalizations.supportedLocales,
      // Même règle que les notifications : langue du téléphone si elle est
      // prise en charge, sinon l'anglais.
      localeListResolutionCallback: (locales, _) =>
          Locale(resolveLanguageCode(null, locales ?? const [])),
      // Material, Cupertino et widgets (sens de lecture RTL pour l'arabe).
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // Agrandissement du texte propre à l'application, cumulé avec le
      // réglage d'accessibilité du système.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: _CombinedTextScaler(
              media.textScaler,
              settings.textScale,
            ),
          ),
          child: child!,
        );
      },
      home: hasLocation ? const HomeShell() : const OnboardingScreen(),
    );
  }
}

class _CombinedTextScaler extends TextScaler {
  const _CombinedTextScaler(this.system, this.factor);

  final TextScaler system;
  final double factor;

  @override
  double scale(double fontSize) => system.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => system.scale(14) / 14 * factor;

  @override
  bool operator ==(Object other) =>
      other is _CombinedTextScaler &&
      other.system == system &&
      other.factor == factor;

  @override
  int get hashCode => Object.hash(system, factor);
}
