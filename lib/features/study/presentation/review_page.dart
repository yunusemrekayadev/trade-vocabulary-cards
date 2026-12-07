import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/study_theme.dart';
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
    final colors = theme.colorScheme;
    final good = StudyPalette.of(context).good;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
        child: Column(
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: good.container,
                shape: BoxShape.circle,
              ),
              child: Icon(
                reviewed == 0
                    ? Icons.self_improvement_rounded
                    : Icons.emoji_events_rounded,
                size: 44,
                color: good.color,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              reviewed == 0 ? s.noDue : s.complete,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              reviewed == 0 ? s.noDueInfo : s.reviewedCount(reviewed),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (remaining > 0) ...[
              const SizedBox(height: 4),
              Text(
                s.remaining(remaining),
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.home_rounded),
              label: Text(s.done),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _card(VocabularyCard card, int total) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = StudyPalette.of(context);
    final step = s.step(_current + 1, total);
    return [
      Text(
        step,
        style: theme.textTheme.titleSmall?.copyWith(color: colors.primary),
      ),
      const SizedBox(height: 10),
      TweenAnimationBuilder<double>(
        tween: Tween(end: (_current + 1) / total),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) =>
            LinearProgressIndicator(value: value, semanticsLabel: step),
      ),
      const SizedBox(height: 16),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(gradient: palette.heroGradient),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.psychology_rounded,
                            size: 16,
                            color: colors.onPrimaryContainer,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              s.recall,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    card.term,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: colors.onSurface,
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _revealed
                        ? Semantics(
                            liveRegion: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 16),
                                Text(
                                  s.meaning,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  card.translation,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(color: colors.primary),
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainer,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.work_outline_rounded,
                                            size: 16,
                                            color: colors.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            s.example,
                                            style: theme.textTheme.labelLarge,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        card.example,
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (!_revealed)
        FilledButton.icon(
          onPressed: () => setState(() => _revealed = true),
          icon: const Icon(Icons.visibility_rounded),
          label: Text(s.reveal),
        )
      else ...[
        Text(s.rate, style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 10.0;
            final columns = constraints.maxWidth < 270
                ? 1
                : constraints.maxWidth < 700
                ? 2
                : 4;
            final width =
                (constraints.maxWidth - (columns - 1) * gap) / columns;
            final labels = [
              (RecallGrade.again, s.again, s.againHelp, Icons.replay_rounded),
              (RecallGrade.hard, s.hard, s.hardHelp, Icons.trending_down),
              (RecallGrade.good, s.good, s.goodHelp, Icons.thumb_up_rounded),
              (RecallGrade.easy, s.easy, s.easyHelp, Icons.bolt_rounded),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (grade, label, help, icon) in labels)
                  SizedBox(
                    width: width,
                    child: _GradeButton(
                      tone: palette.grade(grade),
                      icon: icon,
                      label: label,
                      help: help,
                      onPressed: _saving ? null : () => _rate(card, grade),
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
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: colors.onErrorContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.saveError,
                      style: TextStyle(color: colors.onErrorContainer),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ];
  }
}

class _GradeButton extends StatelessWidget {
  const _GradeButton({
    required this.tone,
    required this.icon,
    required this.label,
    required this.help,
    required this.onPressed,
  });

  final ToneColors tone;
  final IconData icon;
  final String label;
  final String help;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: tone.container,
        foregroundColor: tone.color,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tone.color.withValues(alpha: 0.25)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          Text(
            help,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: tone.color.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
