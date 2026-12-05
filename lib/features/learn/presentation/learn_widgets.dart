import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n_extensions.dart';
import '../domain/learn_content.dart';
import 'posture_pictogram.dart';

extension SourceRefL10n on SourceRef {
  String label(AppLocalizations l) => switch (kind) {
    SourceKind.quran => l.sourceQuran(reference),
    SourceKind.bukhari => l.sourceBukhari(reference),
    SourceKind.muslim => l.sourceMuslim(reference),
    SourceKind.abudawud => l.sourceAbuDawud(reference),
    SourceKind.consensus => l.sourceConsensus,
  };
}

/// Liste des sources, en petit, sous un contenu.
class SourcesView extends StatelessWidget {
  const SourcesView(this.sources, {super.key});

  final List<SourceRef> sources;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.menu_book_outlined,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '${l.sourcesLabel} : ${sources.map((s) => s.label(l)).join(' · ')}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Une invocation : arabe, transcription et traduction (sauf en arabe).
class RecitationCard extends StatelessWidget {
  const RecitationCard(this.recitation, {super.key});

  final Recitation recitation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabicUi = context.languageCode == 'ar';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              recitation.title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // Le texte arabe reste de droite à gauche dans toutes les langues.
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                recitation.arabic,
                textAlign: TextAlign.start,
                style: theme.textTheme.headlineSmall?.copyWith(height: 1.9),
              ),
            ),
            if (!isArabicUi) ...[
              const SizedBox(height: 12),
              Text(
                recitation.transliteration,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (recitation.translation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(recitation.translation, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 12),
            SourcesView(recitation.sources),
          ],
        ),
      ),
    );
  }
}

/// Contenu d'une étape (leçon ou prière guidée).
class StepPage extends StatelessWidget {
  const StepPage({
    required this.title,
    required this.text,
    required this.posture,
    required this.recitations,
    required this.sources,
    this.badge,
    super.key,
  });

  final String title;
  final String text;
  final Posture posture;
  final List<Recitation> recitations;
  final List<SourceRef> sources;

  /// Indication courte (ex. « À voix haute »).
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (posture != Posture.none)
          Center(child: PosturePictogram(posture: posture)),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.headlineSmall),
        ),
        if (badge != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Chip(
              avatar: const Icon(Icons.record_voice_over_outlined, size: 18),
              label: Text(badge!),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(text, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 12),
        for (final r in recitations) RecitationCard(r),
        const SizedBox(height: 8),
        SourcesView(sources),
      ],
    );
  }
}

/// Défilement étape par étape avec barre de progression et boutons
/// Précédent / Suivant (utilisables sans geste de balayage).
class StepPager extends StatefulWidget {
  const StepPager({
    required this.title,
    required this.count,
    required this.itemBuilder,
    required this.headerBuilder,
    required this.onFinish,
    super.key,
  });

  final String title;
  final int count;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final String Function(int index) headerBuilder;
  final Future<void> Function() onFinish;

  @override
  State<StepPager> createState() => _StepPagerState();
}

class _StepPagerState extends State<StepPager> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _go(int index) => _controller.animateToPage(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isLast = _index == widget.count - 1;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: (_index + 1) / widget.count),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                widget.headerBuilder(_index),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: Theme.of(context).colorScheme.secondary),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.count,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: widget.itemBuilder,
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _index == 0 ? null : () => _go(_index - 1),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(l.previous),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: isLast
                          ? widget.onFinish
                          : () => _go(_index + 1),
                      icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
                      label: Text(isLast ? l.finish : l.next),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
