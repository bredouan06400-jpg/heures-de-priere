import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n_extensions.dart';
import '../../location/application/location_controller.dart';
import '../../location/presentation/places_screen.dart';
import '../../notifications/application/notification_controller.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../prayer_times/application/prayer_providers.dart';
import '../../prayer_times/domain/prayer_settings.dart';
import '../application/app_settings_controller.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.languageCode;
    final app = ref.watch(appSettingsProvider);
    final appCtrl = ref.read(appSettingsProvider.notifier);
    final prayer = ref.watch(prayerSettingsProvider);
    final effective = ref.watch(effectivePrayerSettingsProvider);
    final prayerCtrl = ref.read(prayerSettingsProvider.notifier);
    final place = ref.watch(currentPlaceProvider);
    final notif = ref.watch(notificationSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        children: [
          _Section(l.sectionPlaces),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(l.myPlaces),
            subtitle: place == null ? null : Text(place.localizedName(lang)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PlacesScreen()),
            ),
          ),

          ListTile(
            leading: Icon(
              notif.masterEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            title: Text(l.notificationsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen(),
              ),
            ),
          ),

          _Section(l.sectionCalculation),
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(l.calculationMethod),
            subtitle: Text(
              prayer.methodChosenByUser
                  ? prayer.method.label(l)
                  : l.methodAutoCurrent(effective.method.label(l)),
            ),
            onTap: () => _pickMethod(context, ref),
          ),
          if (effective.method == CalculationMethodId.custom) ...[
            _AngleSlider(
              label: l.fajrAngle(
                Formats.number(prayer.customFajrAngle, lang, decimals: 1),
              ),
              value: prayer.customFajrAngle,
              onChanged: (v) =>
                  prayerCtrl.update((s) => s.copyWith(customFajrAngle: v)),
            ),
            _AngleSlider(
              label: l.ishaAngle(
                Formats.number(prayer.customIshaAngle, lang, decimals: 1),
              ),
              value: prayer.customIshaAngle,
              onChanged: (v) =>
                  prayerCtrl.update((s) => s.copyWith(customIshaAngle: v)),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.wb_sunny_outlined),
            title: Text(l.asrMadhab),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<AsrMadhab>(
                segments: [
                  ButtonSegment(
                    value: AsrMadhab.standard,
                    label: Text(l.madhabStandard),
                  ),
                  ButtonSegment(
                    value: AsrMadhab.hanafi,
                    label: Text(l.madhabHanafi),
                  ),
                ],
                selected: {prayer.madhab},
                onSelectionChanged: (v) =>
                    prayerCtrl.update((s) => s.copyWith(madhab: v.first)),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: Text(l.highLatitudeRule),
            subtitle: Text(prayer.highLatitudeRule.label(l)),
            onTap: () => _pickOption<HighLatitudeRuleId>(
              context,
              title: l.highLatitudeRule,
              values: HighLatitudeRuleId.values,
              selected: prayer.highLatitudeRule,
              label: (v) => v.label(l),
              onSelected: (v) =>
                  prayerCtrl.update((s) => s.copyWith(highLatitudeRule: v)),
            ),
          ),
          ExpansionTile(
            leading: const Icon(Icons.tune),
            title: Text(l.adjustments),
            subtitle: Text(l.adjustmentsSubtitle),
            children: [
              for (final p in PrayerName.values)
                _Stepper(
                  label: p.label(l),
                  value: prayer.adjustmentFor(p),
                  min: -30,
                  max: 30,
                  format: (v) => l.minutesValue(_signed(v, lang)),
                  onChanged: (v) => prayerCtrl.setAdjustment(p, v),
                ),
            ],
          ),
          _Stepper(
            leading: const Icon(Icons.nightlight_outlined),
            label: l.hijriAdjustment,
            value: prayer.hijriAdjustment,
            min: -2,
            max: 2,
            format: (v) => l.daysValue(_signed(v, lang)),
            onChanged: (v) =>
                prayerCtrl.update((s) => s.copyWith(hijriAdjustment: v)),
          ),

          _Section(l.sectionAppearance),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(l.theme),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(l.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(l.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(l.themeDark),
                  ),
                ],
                selected: {app.themeMode},
                onSelectionChanged: (v) => appCtrl.setThemeMode(v.first),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(l.language),
            subtitle: Text(_languageName(app.languageCode, l)),
            onTap: () => _pickOption<String?>(
              context,
              title: l.language,
              values: [null, ...AppSettings.supportedLanguages],
              selected: app.languageCode,
              label: (v) => _languageName(v, l),
              onSelected: appCtrl.setLanguage,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.format_size),
            title: Text(l.textSize),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<double>(
                segments: [
                  ButtonSegment(value: 1.0, label: Text(l.textSizeNormal)),
                  ButtonSegment(value: 1.15, label: Text(l.textSizeLarge)),
                  ButtonSegment(value: 1.3, label: Text(l.textSizeExtraLarge)),
                ],
                selected: {app.textScale},
                onSelectionChanged: (v) => appCtrl.setTextScale(v.first),
              ),
            ),
          ),

          _Section(l.sectionAbout),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l.privacyPolicy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PrivacyPolicyScreen(),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dataset_outlined),
            title: Text(l.dataSources),
            subtitle: Text(l.dataSourcesBody),
            isThreeLine: true,
          ),
          AboutListTile(
            icon: const Icon(Icons.info_outline),
            applicationName: l.appTitle,
            applicationVersion: '1.0.0',
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static String _signed(int v, String lang) =>
      v > 0 ? '+${Formats.number(v, lang)}' : Formats.number(v, lang);

  static String _languageName(String? code, AppLocalizations l) =>
      switch (code) {
        'fr' => 'Français',
        'ar' => 'العربية',
        'en' => 'English',
        _ => l.languageSystem,
      };

  Future<void> _pickMethod(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prayer = ref.read(prayerSettingsProvider);
    final country = ref.read(currentPlaceProvider)?.countryCode;
    final recommended = recommendedMethodForCountry(country);
    return _pickOption<CalculationMethodId?>(
      context,
      title: l.calculationMethod,
      values: [null, ...CalculationMethodId.values],
      selected: prayer.methodChosenByUser ? prayer.method : null,
      label: (v) =>
          v == null ? l.methodAutoCurrent(recommended.label(l)) : v.label(l),
      onSelected: ref.read(prayerSettingsProvider.notifier).setMethod,
    );
  }
}

/// Liste de choix dans une boîte de dialogue.
Future<void> _pickOption<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T selected,
  required String Function(T) label,
  required void Function(T) onSelected,
}) => showDialog<void>(
  context: context,
  builder: (ctx) => SimpleDialog(
    title: Text(title),
    children: [
      for (final v in values)
        ListTile(
          leading: Icon(
            v == selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: Theme.of(ctx).colorScheme.primary,
          ),
          title: Text(label(v)),
          selected: v == selected,
          onTap: () {
            onSelected(v);
            Navigator.of(ctx).pop();
          },
        ),
    ],
  ),
);

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 4),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}

class _AngleSlider extends StatelessWidget {
  const _AngleSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 56, end: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        Slider(
          value: value.clamp(10, 22),
          min: 10,
          max: 22,
          divisions: 24,
          label: label,
          onChanged: onChanged,
        ),
      ],
    ),
  );
}

/// Réglage numérique avec boutons − / +.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
    this.leading,
  });

  final Widget? leading;
  final String label;
  final int value;
  final int min;
  final int max;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: leading,
    title: Text(label),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: '−',
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 64,
          child: Text(
            format(value),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        IconButton(
          tooltip: '+',
          icon: const Icon(Icons.add_circle_outline),
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    ),
  );
}
