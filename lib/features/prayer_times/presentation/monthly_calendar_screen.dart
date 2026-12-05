import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../shared/l10n_extensions.dart';
import '../../location/application/location_controller.dart';
import '../application/calendar_export.dart';
import '../application/calendar_pdf.dart';
import '../application/prayer_providers.dart';
import '../domain/hijri_date.dart';
import '../domain/month_timetable.dart';
import '../domain/prayer_settings.dart';

enum _PdfAction { share, print }

/// Horaires du mois, jour par jour.
class MonthlyCalendarScreen extends ConsumerStatefulWidget {
  const MonthlyCalendarScreen({super.key});

  @override
  ConsumerState<MonthlyCalendarScreen> createState() =>
      _MonthlyCalendarScreenState();
}

class _MonthlyCalendarScreenState extends ConsumerState<MonthlyCalendarScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  bool _exporting = false;

  /// Crée le PDF du mois affiché, entièrement sur le téléphone.
  Future<void> _export(_PdfAction action) async {
    final place = ref.read(currentPlaceProvider);
    if (place == null || _exporting) return;
    final l = context.l10n;
    final lang = context.languageCode;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final timetable = buildMonthTimetable(
        place: place,
        year: _month.year,
        month: _month.month,
        settings: ref.read(effectivePrayerSettingsProvider),
      );
      final bytes = await buildCalendarPdf(
        timetable,
        languageCode: lang,
        fonts: await ref.read(calendarPdfFontsProvider.future),
        generatedAt: DateTime.now(),
      );
      final output = ref.read(pdfOutputProvider);
      final name = calendarPdfFileName(timetable);
      switch (action) {
        case _PdfAction.share:
          await output.share(bytes, name);
        case _PdfAction.print:
          await output.printPdf(bytes, name);
      }
    } on Object catch (e) {
      debugPrint('Export PDF impossible : $e');
      messenger.showSnackBar(SnackBar(content: Text(l.pdfError)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _shift(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final theme = Theme.of(context);
    final place = ref.watch(currentPlaceProvider);
    final hijriAdjust = ref.watch(
      effectivePrayerSettingsProvider.select((s) => s.hijriAdjustment),
    );
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    // « Aujourd'hui » selon le fuseau de la ville affichée.
    final today = place == null
        ? DateTime.now()
        : tz.TZDateTime.now(placeLocation(place));

    return Scaffold(
      appBar: AppBar(
        title: Text(l.monthlyCalendar),
        actions: [
          if (_exporting)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (place != null)
            PopupMenuButton<_PdfAction>(
              tooltip: l.exportPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onSelected: _export,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _PdfAction.share,
                  child: ListTile(
                    leading: const Icon(Icons.ios_share),
                    title: Text(l.pdfShare),
                  ),
                ),
                PopupMenuItem(
                  value: _PdfAction.print,
                  child: ListTile(
                    leading: const Icon(Icons.print_outlined),
                    title: Text(l.pdfPrint),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: l.previousMonth,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shift(-1),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        DateFormat.yMMMM(lang).format(_month),
                        style: theme.textTheme.titleMedium,
                      ),
                      if (place != null)
                        Text(
                          place.localizedName(lang),
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l.nextMonth,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shift(1),
                ),
              ],
            ),
          ),
          _HeaderRow(l10nDay: l.dayColumn),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: daysInMonth,
              itemBuilder: (context, i) {
                final date = DateTime(_month.year, _month.month, i + 1);
                final times = ref.watch(dayPrayerTimesProvider(dayKeyOf(date)));
                if (times == null) return const SizedBox.shrink();
                final isToday =
                    date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;
                final hijri = HijriDate.fromGregorian(
                  date,
                  adjustmentDays: hijriAdjust,
                );
                return Container(
                  color: isToday
                      ? theme.colorScheme.secondary.withValues(alpha: 0.22)
                      : (i.isEven
                            ? null
                            : theme.colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.35)),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 56,
                        child: Column(
                          children: [
                            Text(
                              '${DateFormat.E(lang).format(date)} '
                              '${Formats.number(date.day, lang)}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: isToday ? FontWeight.bold : null,
                              ),
                            ),
                            Text(
                              Formats.number(hijri.day, lang),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (final p in PrayerName.values)
                        Expanded(
                          child: Text(
                            Formats.time(times[p], lang),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: p.isPrayer
                                  ? null
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.l10nDay});

  final String l10nDay;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(l10nDay, textAlign: TextAlign.center, style: style),
          ),
          for (final p in PrayerName.values)
            Expanded(
              child: Text(
                p.label(l),
                textAlign: TextAlign.center,
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
