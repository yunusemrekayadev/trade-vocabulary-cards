import 'package:flutter_test/flutter_test.dart';
import 'package:trade_vocabulary_cards/features/study/domain/schedule.dart';
import 'package:trade_vocabulary_cards/features/study/domain/vocabulary.dart';

import 'support/fixtures.dart';

void main() {
  const scheduler = SpacedRepetition();
  const today = 21000;

  test('new card intervals differ for all recall grades', () {
    final again = scheduler.grade(null, RecallGrade.again, today);
    final hard = scheduler.grade(null, RecallGrade.hard, today);
    final good = scheduler.grade(null, RecallGrade.good, today);
    final easy = scheduler.grade(null, RecallGrade.easy, today);
    expect([again.stage, hard.stage, good.stage, easy.stage], [0, 0, 1, 2]);
    expect(
      [again.dueDay, hard.dueDay, good.dueDay, easy.dueDay],
      [today, today + 1, today + 1, today + 3],
    );
    expect(easy.lastReviewDay, today);
    expect(easy.attempts, 1);
  });

  test('repeat recall caps the stage and a lapse resets it', () {
    const advanced = CardProgress(
      stage: 7,
      attempts: 9,
      dueDay: today,
      lastReviewDay: today - 180,
    );
    final easy = scheduler.grade(advanced, RecallGrade.easy, today);
    final hard = scheduler.grade(advanced, RecallGrade.hard, today);
    final again = scheduler.grade(advanced, RecallGrade.again, today);
    expect(easy.stage, 7);
    expect(easy.dueDay, today + 180);
    expect(hard.stage, 7);
    expect(hard.dueDay, today + 90);
    expect(again.stage, 0);
    expect(again.dueDay, today);
    expect(again.attempts, 10);
  });

  test('due queue sorts overdue and seen cards ahead of new cards', () {
    VocabularyCard card(String id) =>
        VocabularyCard(id: id, term: id, translation: id, example: id);
    final current = scheduler.grade(null, RecallGrade.again, today);
    final future = scheduler.grade(null, RecallGrade.good, today);
    final overdue = scheduler.grade(null, RecallGrade.good, today - 3);
    final ordered = SpacedRepetition.due(
      [backup, patch, card('late'), card('new-b'), card('new-a')],
      {backup.id: current, patch.id: future, 'late': overdue},
      today,
    );
    expect(ordered.map((card) => card.id), [
      'late',
      'backup',
      'new-a',
      'new-b',
    ]);
  });

  test(
    'scheduling uses calendar dates across month and leap-day boundaries',
    () {
      final february = studyDay(DateTime(2028, 2, 28, 23, 59));
      final leapDay = studyDay(DateTime(2028, 2, 29));
      final march = studyDay(DateTime(2028, 3, 1));
      expect(leapDay, february + 1);
      expect(march, leapDay + 1);
      expect(dateForStudyDay(leapDay), DateTime.utc(2028, 2, 29));
    },
  );
}
