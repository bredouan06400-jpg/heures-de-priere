import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n_extensions.dart';
import '../../location/presentation/places_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../application/prayer_providers.dart';
import '../domain/prayer_settings.dart';
import 'monthly_calendar_screen.dart';

/// Écran principal : date, compte à rebours et horaires du jour.
class PrayerTimesScreen extends ConsumerWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.languageCode;
    final dashboard = ref.watch(prayerDashboardProvider);
    if (dashboard == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final theme = Theme.of(context);
    final method = ref.watch(effectivePrayerSettingsProvider).method;
    final moment = dashboard.moment;
    final remaining = moment.remaining(dashboard.now);

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          button: true,
          label: l.changePlace,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PlacesScreen()),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.place_outlined, size: 20),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      dashboard.place.localizedName(lang),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: l.notificationsTitle,
            icon: const Icon(Icons.notifications_none),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: l.monthlyCalendar,
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MonthlyCalendarScreen(),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Dates grégorienne et hégirienne.
          Text(
            Formats.longDate(dashboard.now, lang),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            dashboard.hijri.format(lang),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // Prochaine prière et compte à rebours.
          Card(
            color: theme.colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Semantics(
                liveRegion: false,
                label:
                    '${l.nextPrayerIn(moment.next.label(l))} '
                    '${remaining.inHours} h ${remaining.inMinutes % 60} min',
                excludeSemantics: true,
                child: Column(
                  children: [
                    Text(
                      l.nextPrayerIn(moment.next.label(l)),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formats.countdown(remaining, lang),
                      style: theme.textTheme.displayMedium?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    Text(
                      Formats.time(moment.nextTime, lang),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Horaires du jour.
          Card(
            child: Column(
              children: [
                for (final p in PrayerName.values)
                  _PrayerRow(
                    prayer: p,
                    time: Formats.time(dashboard.today[p], lang),
                    isCurrent: p == moment.current,
                    isNext: p == moment.next,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.methodUsed(method.label(l)),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          Text(
            l.timesShownIn(
              dashboard.place.localizedName(lang),
              dashboard.place.timeZone,
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.time,
    required this.isCurrent,
    required this.isNext,
  });

  final PrayerName prayer;
  final String time;
  final bool isCurrent;
  final bool isNext;

  IconData get _icon => switch (prayer) {
    PrayerName.fajr => Icons.nights_stay_outlined,
    PrayerName.sunrise => Icons.wb_twilight,
    PrayerName.dhuhr => Icons.wb_sunny_outlined,
    PrayerName.asr => Icons.wb_sunny,
    PrayerName.maghrib => Icons.wb_twilight_outlined,
    PrayerName.isha => Icons.dark_mode_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = !prayer.isPrayer;
    final color = muted
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.onSurface;
    return Container(
      decoration: BoxDecoration(
        color: isCurrent
            ? theme.colorScheme.secondary.withValues(alpha: 0.22)
            : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(
          _icon,
          color: isCurrent ? theme.colorScheme.primary : color,
        ),
        // Wrap : le badge passe à la ligne sur les petits écrans ou avec un
        // texte agrandi, au lieu de déborder.
        title: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              prayer.label(l),
              style: theme.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: isCurrent || isNext ? FontWeight.bold : null,
              ),
            ),
            if (isCurrent)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l.currentPrayerLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
          ],
        ),
        trailing: Text(
          time,
          style: theme.textTheme.titleLarge?.copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
            fontWeight: isCurrent || isNext ? FontWeight.bold : null,
          ),
        ),
      ),
    );
  }
}
