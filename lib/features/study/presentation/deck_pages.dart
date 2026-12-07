import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    final reviewed =
        ref
            .watch(studyProvider)
            .value
            ?.progress
            .values
            .where((card) => card.lastReviewDay == today)
            .length ??
        0;
    final due = ref.watch(dueCardsProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return StudyPage(
      title: s.appTitle,
      actions: [
        IconButton(
          tooltip: s.settings,
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.tune_outlined),
        ),
        const SizedBox(width: 8),
      ],
      children: due.when(
        loading: () => [const LinearProgressIndicator()],
        error: (_, _) => [const StudyReadError()],
        data: (cards) {
          final dueIds = cards.map((card) => card.id).toSet();
          return [
            Container(
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(28),
              ),
              padding: const EdgeInsets.all(23),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.homeTitle,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.homeInfo,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _StudyStat(
                          label: s.dueToday,
                          value: cards.length,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StudyStat(
                          label: s.reviewedToday,
                          value: reviewed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  if (cards.isEmpty)
                    Text(
                      s.noDue,
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    FilledButton.icon(
                      onPressed: () => context.push('/review'),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(s.review),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Text(
              s.decks,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 780
                    ? 3
                    : constraints.maxWidth >= 530
                    ? 2
                    : 1;
                const spacing = 12.0;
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
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 17,
                  color: colors.onSurfaceVariant,
                ),
                Text(
                  s.offline,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ];
        },
      ),
    );
  }
}

class _StudyStat extends StatelessWidget {
  const _StudyStat({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: color)),
        Text(
          '$value',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _DeckCard extends StatelessWidget {
  const _DeckCard({required this.deck, required this.dueCount});
  final VocabularyDeck deck;
  final int dueCount;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = topicTitle(s, deck.topic);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/deck/${deck.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  topicIcon(deck.topic),
                  color: colors.onSecondaryContainer,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${s.cardCount(deck.cards.length)} · ${s.cardsDue(dueCount)}',
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: colors.onSurfaceVariant,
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
      value.toLowerCase().replaceAll('i\u0307', 'i').replaceAll('ı', 'i');

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final snapshot = ref.watch(studyProvider);
    final today = ref.watch(currentDayProvider);
    final deck = widget.deck;
    final colors = Theme.of(context).colorScheme;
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
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  '${s.cardCount(deck.cards.length)} · ${s.cardsDue(due)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (due > 0)
                  FilledButton.icon(
                    onPressed: () => context.push('/review/${deck.id}'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(s.review),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              maxLength: 120,
              decoration: InputDecoration(
                labelText: s.search,
                prefixIcon: const Icon(Icons.search),
                counterText: '',
              ),
              onChanged: (text) => setState(() => _search = text.trim()),
            ),
            const SizedBox(height: 18),
            Text(s.library, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 9),
            if (visible.isEmpty) Text(s.noMatches),
            for (final card in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    key: ValueKey(card.id),
                    title: Text(card.term),
                    subtitle: Text(card.translation),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(card.example),
                      ),
                      const SizedBox(height: 8),
                      Text(switch (state.progress[card.id]) {
                        null => s.unstudied,
                        final progress => s.nextReview(
                          MaterialLocalizations.of(
                            context,
                          ).formatShortDate(dateForStudyDay(progress.dueDay)),
                        ),
                      }, style: TextStyle(color: colors.onSurfaceVariant)),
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
