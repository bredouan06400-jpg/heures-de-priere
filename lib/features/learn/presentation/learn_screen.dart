import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n_extensions.dart';
import '../application/learn_providers.dart';
import '../domain/guided_prayer.dart';
import '../domain/learn_content.dart';
import 'lesson_screens.dart';

/// Onglet « Apprendre » : leçons, prière guidée, invocations, progression.
class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(learnContentProvider(context.languageCode));
    return Scaffold(
      appBar: AppBar(title: Text(l.learnTitle)),
      body: switch (async) {
        AsyncData(:final value) => _LearnHome(value),
        AsyncError() => Center(child: Text(l.learnContentError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _LearnHome extends ConsumerWidget {
  const _LearnHome(this.content);

  final LearnContent content;

  static IconData _icon(String name) => switch (name) {
    'checklist' => Icons.checklist,
    'water' => Icons.water_drop_outlined,
    'prayer' => Icons.self_improvement,
    'count' => Icons.format_list_numbered,
    _ => Icons.menu_book_outlined,
  };

  void _open(BuildContext context, Widget screen) {
    // Le message « Leçon terminée » masquerait les boutons de l'écran suivant.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.resetProgress),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.resetProgress),
          ),
        ],
      ),
    );
    if (ok ?? false) await ref.read(learnProgressProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.languageCode;
    final theme = Theme.of(context);
    final progress = ref.watch(learnProgressProvider);
    final done = content.lessons
        .where((x) => progress.completedLessons.contains(x.id))
        .length;
    final total = content.lessons.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (!content.reviewed)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            color: theme.colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.learnReviewPending,
                      style: TextStyle(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.learnProgress(
                  Formats.number(done, lang),
                  Formats.number(total, lang),
                ),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
        _Section(l.learnLessons),
        for (final lesson in content.lessons)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                _icon(lesson.icon),
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(lesson.title),
            subtitle: Text(lesson.summary),
            trailing: progress.completedLessons.contains(lesson.id)
                ? Icon(
                    Icons.check_circle,
                    color: theme.colorScheme.primary,
                    semanticLabel: l.lessonCompleted,
                  )
                : const Icon(Icons.chevron_right),
            onTap: () => _open(context, LessonScreen(lessonId: lesson.id)),
          ),
        _Section(l.guidedPrayer),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l.guidedPrayerSubtitle,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        for (final spec in GuidedPrayerSpec.all)
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: Text(spec.prayer.label(l)),
            subtitle: Text(
              [
                l.rakaatCount(Formats.number(spec.rakaat, lang)),
                if ((progress.guidedCount[spec.prayer] ?? 0) > 0)
                  l.guidedTimesDone(
                    Formats.number(progress.guidedCount[spec.prayer]!, lang),
                  ),
              ].join(' · '),
            ),
            onTap: () => _open(context, GuidedPrayerScreen(spec: spec)),
          ),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.format_quote_outlined),
          title: Text(l.recitationsTitle),
          subtitle: Text(l.recitationsSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, const RecitationsScreen()),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text(
            content.disclaimer,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (done > 0 || progress.guidedCount.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: TextButton(
                onPressed: () => _confirmReset(context, ref),
                child: Text(l.resetProgress),
              ),
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 8),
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
