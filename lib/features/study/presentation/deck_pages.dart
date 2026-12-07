import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/study_theme.dart';
import '../domain/schedule.dart';
import '../domain/study_repository.dart';
import '../domain/vocabulary.dart';
import 'study_providers.dart';
import 'study_widgets.dart';

class DailyStudyPage extends ConsumerWidget {
  const DailyStudyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.strings;
    final catalog = ref.watch(catalogProvider);
    final today = ref.watch(currentDayProvider);
    final progress = ref.watch(studyProvider).value?.progress ?? const {};
    final reviewed = progress.values
        .where((card) => card.lastReviewDay == today)
        .length;
    final due = ref.watch(dueCardsProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return StudyPage(
      title: s.appTitle,
      actions: [
        TextButton(
          onPressed: () => context.push('/settings'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.tune_rounded, size: 20),
              const SizedBox(width: 6),
              Text(s.settings),
            ],
          ),
        ),
        const SizedBox(width: 8),
      ],
      children: due.when(
        loading: () => [const LinearProgressIndicator()],
        error: (_, _) => [const StudyReadError()],
        data: (cards) {
          final dueIds = cards.map((card) => card.id).toSet();
          return [
            _DailyHero(due: cards.length, reviewed: reviewed),
            const SizedBox(height: 32),
            SectionHeader(s.decks),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 780
                    ? 3
                    : constraints.maxWidth >= 530
                    ? 2
                    : 1;
                const spacing = 14.0;
                final width =
                    (constraints.maxWidth - (columns - 1) * spacing) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final deck in catalog.decks)
                      SizedBox(
                        width: width,
                        child: _DeckCard(
                          deck: deck,
                          dueCount: deck.cards
                              .where((card) => dueIds.contains(card.id))
                              .length,
                          studiedCount: deck.cards
                              .where((card) => progress.containsKey(card.id))
                              .length,
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),
                    Text(
                      s.offline,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
      ),
    );
  }
}

class _DailyHero extends StatelessWidget {
  const _DailyHero({required this.due, required this.reviewed});
  final int due;
  final int reviewed;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    final onHero = palette.onHero;
    final total = due + reviewed;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -50,
            child: _Glow(size: 180, color: onHero.withValues(alpha: 0.10)),
          ),
          Positioned(
            right: 50,
            bottom: -70,
            child: _Glow(size: 140, color: onHero.withValues(alpha: 0.07)),
          ),
          Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(
                  icon: Icons.style_rounded,
                  color: onHero,
                  background: onHero.withValues(alpha: 0.18),
                  size: 44,
                ),
                const SizedBox(height: 18),
                Text(
                  s.homeTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: onHero,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.homeInfo,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: onHero.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 22),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _HeroStat(
                          icon: Icons.schedule_rounded,
                          label: s.dueToday,
                          value: due,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HeroStat(
                          icon: Icons.check_circle_rounded,
                          label: s.reviewedToday,
                          value: reviewed,
                        ),
                      ),
                    ],
                  ),
                ),
                if (total > 0) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: reviewed / total,
                    minHeight: 6,
                    color: onHero,
                    backgroundColor: onHero.withValues(alpha: 0.22),
                  ),
                ],
                const SizedBox(height: 22),
                if (due == 0)
                  Row(
                    children: [
                      Icon(Icons.celebration_rounded, color: onHero),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.noDue,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: onHero,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  FilledButton.icon(
                    onPressed: () => context.push('/review'),
                    style: FilledButton.styleFrom(
                      backgroundColor: onHero,
                      foregroundColor: StudyBrand.deepTeal,
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(s.review),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    ),
  );
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = StudyPalette.of(context).onHero;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color.withValues(alpha: 0.85)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: color.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: theme.textTheme.headlineMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _DeckCard extends StatelessWidget {
  const _DeckCard({
    required this.deck,
    required this.dueCount,
    required this.studiedCount,
  });
  final VocabularyDeck deck;
  final int dueCount;
  final int studiedCount;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tone = StudyPalette.of(context).topic(deck.topic);
    final title = topicTitle(s, deck.topic);
    final total = deck.cards.length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/deck/${deck.id}'),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: topicIcon(deck.topic),
                    color: tone.color,
                    background: tone.container,
                  ),
                  const Spacer(),
                  if (dueCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tone.container,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$dueCount',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: tone.color,
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                '${s.cardCount(total)} · ${s.cardsDue(dueCount)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: total == 0 ? 0 : studiedCount / total,
                minHeight: 6,
                color: tone.color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DeckPage extends ConsumerStatefulWidget {
  const DeckPage({required this.deck, super.key});
  final VocabularyDeck deck;

  @override
  ConsumerState<DeckPage> createState() => _DeckPageState();
}

class _DeckPageState extends ConsumerState<DeckPage> {
  String _search = '';

  String _fold(String value) =>
      value.toLowerCase().replaceAll('i̇', 'i').replaceAll('ı', 'i');

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final snapshot = ref.watch(studyProvider);
    final today = ref.watch(currentDayProvider);
    final deck = widget.deck;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tone = StudyPalette.of(context).topic(deck.topic);
    return StudyPage(
      title: topicTitle(s, deck.topic),
      children: snapshot.when(
        loading: () => [const LinearProgressIndicator()],
        error: (_, _) => [const StudyReadError()],
        data: (StudySnapshot state) {
          final due = SpacedRepetition.due(
            deck.cards,
            state.progress,
            today,
          ).length;
          final visible = deck.cards.where(
            (card) =>
                _fold('${card.term} ${card.translation}')
                    .contains(_fold(_search)),
          );
          return [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: tone.container,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconBadge(
                        icon: topicIcon(deck.topic),
                        color: tone.container,
                        background: tone.color,
                        size: 52,
                      ),
                      const SizedBox(width: 14),
                      Flexible(
                        child: Text(
                          '${s.cardCount(deck.cards.length)} · ${s.cardsDue(due)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: tone.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (due > 0)
                    FilledButton.icon(
                      onPressed: () => context.push('/review/${deck.id}'),
                      style: FilledButton.styleFrom(
                        backgroundColor: tone.color,
                        foregroundColor: tone.container,
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(s.review),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              maxLength: 120,
              decoration: InputDecoration(
                hintText: s.search,
                prefixIcon: const Icon(Icons.search_rounded),
                counterText: '',
              ),
              onChanged: (text) => setState(() => _search = text.trim()),
            ),
            const SizedBox(height: 24),
            SectionHeader(
              s.library,
              trailing: Text(
                '${visible.length}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.manage_search_rounded,
                      size: 40,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.noMatches,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            for (final card in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    key: ValueKey(card.id),
                    leading: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: state.progress.containsKey(card.id)
                            ? tone.color
                            : colors.outlineVariant,
                      ),
                    ),
                    minTileHeight: 64,
                    title: Text(
                      card.term,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      card.translation,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.format_quote_rounded,
                              size: 20,
                              color: tone.color,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                card.example,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.event_repeat_rounded,
                            size: 16,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              switch (state.progress[card.id]) {
                                null => s.unstudied,
                                final progress => s.nextReview(
                                  MaterialLocalizations.of(context)
                                      .formatShortDate(
                                        dateForStudyDay(progress.dueDay),
                                      ),
                                ),
                              },
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ];
        },
      ),
    );
  }
}
