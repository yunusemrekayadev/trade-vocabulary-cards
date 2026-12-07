import 'dart:math';

import 'vocabulary.dart';

enum RecallGrade { again, hard, good, easy }

const _dayMillis = Duration.millisecondsPerDay;
int studyDay(DateTime localDate) =>
    DateTime.utc(
      localDate.year,
      localDate.month,
      localDate.day,
    ).millisecondsSinceEpoch ~/
    _dayMillis;
DateTime dateForStudyDay(int day) =>
    DateTime.fromMillisecondsSinceEpoch(day * _dayMillis, isUtc: true);

class CardProgress {
  const CardProgress({
    required this.dueDay,
    required this.stage,
    required this.attempts,
    required this.lastReviewDay,
  });

  final int dueDay;
  final int stage;
  final int attempts;
  final int lastReviewDay;
}

class SpacedRepetition {
  const SpacedRepetition();

  static const intervals = [1, 3, 7, 14, 30, 60, 120, 180];
  static const maxStage = 7;

  CardProgress grade(CardProgress? previous, RecallGrade grade, int today) {
    final stage = previous?.stage ?? 0;
    final (nextStage, delay) = switch (grade) {
      RecallGrade.again => (0, 0),
      RecallGrade.hard => (stage, max(1, intervals[stage] ~/ 2)),
      RecallGrade.good => (min(maxStage, stage + 1), intervals[stage]),
      RecallGrade.easy => (
        min(maxStage, stage + 2),
        intervals[min(maxStage, stage + 1)],
      ),
    };
    return CardProgress(
      dueDay: today + delay,
      stage: nextStage,
      attempts: (previous?.attempts ?? 0) + 1,
      lastReviewDay: today,
    );
  }

  static List<VocabularyCard> due(
    Iterable<VocabularyCard> cards,
    Map<String, CardProgress> progress,
    int today,
  ) {
    final due = cards
        .where((card) => (progress[card.id]?.dueDay ?? today) <= today)
        .toList();
    due.sort((first, second) {
      final firstDay = progress[first.id]?.dueDay ?? today;
      final secondDay = progress[second.id]?.dueDay ?? today;
      final dateOrder = firstDay.compareTo(secondDay);
      if (dateOrder != 0) return dateOrder;
      final firstIsNew = progress[first.id] == null;
      final secondIsNew = progress[second.id] == null;
      if (firstIsNew != secondIsNew) return firstIsNew ? 1 : -1;
      return first.id.compareTo(second.id);
    });
    return due;
  }
}
