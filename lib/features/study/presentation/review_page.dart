import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/schedule.dart';
import '../domain/study_repository.dart';
import '../domain/vocabulary.dart';
import 'study_providers.dart';
import 'study_widgets.dart';

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({this.deck, super.key});
  final VocabularyDeck? deck;

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  List<VocabularyCard>? _queue;
  int _current = 0;
  bool _revealed = false;
  bool _saving = false;
  bool _failed = false;

  Future<void> _rate(VocabularyCard card, RecallGrade rating) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final result = await ref.read(studyProvider.notifier).rate(card, rating);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = result is StudyFailure<void>;
      if (!_failed) {
        _current++;
        _revealed = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final snapshot = ref.watch(studyProvider);
    final today = ref.watch(currentDayProvider);
    final source = widget.deck?.cards ?? ref.watch(catalogProvider).cards;
    return PopScope(
      canPop: !_saving,
      child: StudyPage(
        title: s.practiceTitle,
        children: snapshot.when(
          loading: () => [const LinearProgressIndicator()],
          error: (_, _) => [const StudyReadError()],
          data: (state) {
            final queue = _queue ??= List.unmodifiable(
              SpacedRepetition.due(source, state.progress, today),
            );
            if (_current == queue.length) {
              final remaining = SpacedRepetition.due(
                source,
                state.progress,
                today,
              ).length;
              return [_result(queue.length, remaining)];
            }
            return _card(queue[_current], queue.length);
          },
        ),
      ),
    );
  }

  Widget _result(int reviewed, int remaining) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.task_alt, size: 40, color: theme.colorScheme.primary),
            const SizedBox(height: 14),
            Text(
              reviewed == 0 ? s.noDue : s.complete,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(reviewed == 0 ? s.noDueInfo : s.reviewedCount(reviewed)),
            if (remaining > 0) Text(s.remaining(remaining)),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => context.go('/'), child: Text(s.done)),
          ],
        ),
      ),
    );
  }

  List<Widget> _card(VocabularyCard card, int total) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final step = s.step(_current + 1, total);
    return [
      Text(step, style: theme.textTheme.titleSmall),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: (_current + 1) / total,
        semanticsLabel: step,
      ),
      const SizedBox(height: 19),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.recall, style: TextStyle(color: colors.onSurfaceVariant)),
              const SizedBox(height: 12),
              Text(
                card.term,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
              if (_revealed) ...[
                const Divider(height: 30),
                Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(s.meaning, style: theme.textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text(card.translation, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 16),
                      Text(s.example, style: theme.textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text(card.example),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 17),
      if (!_revealed)
        FilledButton.icon(
          onPressed: () => setState(() => _revealed = true),
          icon: const Icon(Icons.visibility_outlined),
          label: Text(s.reveal),
        )
      else ...[
        Text(s.rate, style: theme.textTheme.titleMedium),
        const SizedBox(height: 9),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            final columns = constraints.maxWidth < 270
                ? 1
                : constraints.maxWidth < 700
                ? 2
                : 4;
            final width =
                (constraints.maxWidth - (columns - 1) * gap) / columns;
            final labels = [
              (RecallGrade.again, s.again, s.againHelp),
              (RecallGrade.hard, s.hard, s.hardHelp),
              (RecallGrade.good, s.good, s.goodHelp),
              (RecallGrade.easy, s.easy, s.easyHelp),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (grade, label, help) in labels)
                  SizedBox(
                    width: width,
                    child: FilledButton.tonal(
                      onPressed: _saving ? null : () => _rate(card, grade),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            help,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (_saving) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],
        if (_failed) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(s.saveError, style: TextStyle(color: colors.error)),
          ),
        ],
      ],
    ];
  }
}
