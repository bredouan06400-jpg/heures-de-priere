import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n_extensions.dart';
import '../application/learn_providers.dart';
import '../domain/guided_prayer.dart';
import '../domain/learn_content.dart';
import 'learn_widgets.dart';

/// Affiche [builder] une fois le contenu chargé dans la langue de l'interface.
class _WithContent extends ConsumerWidget {
  const _WithContent({required this.title, required this.builder});

  final String title;
  final Widget Function(BuildContext context, LearnContent content) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(learnContentProvider(context.languageCode));
    return switch (async) {
      AsyncData(:final value) => builder(context, value),
      AsyncError() => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: Text(context.l10n.learnContentError)),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

/// Une leçon, étape par étape.
class LessonScreen extends ConsumerWidget {
  const LessonScreen({required this.lessonId, super.key});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return _WithContent(
      title: l.learnTitle,
      builder: (context, content) {
        final lesson = content.lesson(lessonId);
        if (lesson == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l.learnContentError)),
          );
        }
        final lang = context.languageCode;
        return StepPager(
          title: lesson.title,
          count: lesson.steps.length,
          headerBuilder: (i) => l.stepProgress(
            Formats.number(i + 1, lang),
            Formats.number(lesson.steps.length, lang),
          ),
          itemBuilder: (context, i) {
            final step = lesson.steps[i];
            return StepPage(
              title: step.title,
              text: step.text,
              posture: step.posture,
              recitations: step.recitations,
              sources: step.sources,
            );
          },
          onFinish: () async {
            await ref
                .read(learnProgressProvider.notifier)
                .completeLesson(lesson.id);
            if (!context.mounted) return;
            final messenger = ScaffoldMessenger.of(context);
            Navigator.of(context).pop();
            messenger.showSnackBar(SnackBar(content: Text(l.lessonCompleted)));
          },
        );
      },
    );
  }
}

/// Prière guidée : chaque position, rak'a par rak'a.
class GuidedPrayerScreen extends ConsumerWidget {
  const GuidedPrayerScreen({required this.spec, super.key});

  final GuidedPrayerSpec spec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.languageCode;
    final steps = buildGuidedSequence(spec);
    final title = '${l.guidedPrayer} · ${spec.prayer.label(l)}';
    return _WithContent(
      title: title,
      builder: (context, content) => StepPager(
        title: title,
        count: steps.length,
        headerBuilder: (i) =>
            '${l.rakaaProgress(Formats.number(steps[i].rakaa, lang), Formats.number(spec.rakaat, lang))}'
            ' · '
            '${l.stepProgress(Formats.number(i + 1, lang), Formats.number(steps.length, lang))}',
        itemBuilder: (context, i) {
          final step = steps[i];
          final info = content.guided[step.kind]!;
          return StepPage(
            title: info.title,
            text: info.text,
            posture: info.posture,
            recitations: info.recitations,
            sources: info.sources,
            badge: switch (step.aloud) {
              true => l.recitedAloud,
              false => l.recitedSilently,
              null => null,
            },
          );
        },
        onFinish: () async {
          await ref
              .read(learnProgressProvider.notifier)
              .completeGuided(spec.prayer);
          if (!context.mounted) return;
          final messenger = ScaffoldMessenger.of(context);
          Navigator.of(context).pop();
          messenger.showSnackBar(SnackBar(content: Text(l.guidedCompleted)));
        },
      ),
    );
  }
}

/// Toutes les invocations de la prière, avec leurs sources.
class RecitationsScreen extends StatelessWidget {
  const RecitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _WithContent(
      title: l.recitationsTitle,
      builder: (context, content) => Scaffold(
        appBar: AppBar(title: Text(l.recitationsTitle)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final r in content.recitations.values) RecitationCard(r),
          ],
        ),
      ),
    );
  }
}
