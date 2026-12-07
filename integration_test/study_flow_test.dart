import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:integration_test/integration_test.dart';
import 'package:trade_vocabulary_cards/features/study/data/hive_study_repository.dart';
import 'package:trade_vocabulary_cards/features/study/domain/study_repository.dart';
import 'package:trade_vocabulary_cards/main.dart' as app;

import '../test/support/fixtures.dart';

Future<void> waitFor(WidgetTester tester, Finder target) async {
  final timeout = Stopwatch()..start();
  while (target.evaluate().isEmpty &&
      timeout.elapsed < const Duration(seconds: 12)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
  await tester.pumpAndSettle();
}

Finder _pageScroll() => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

Future<void> tap(WidgetTester tester, String label) async {
  final text = find.text(label);
  if (text.evaluate().isEmpty) {
    await tester.scrollUntilVisible(text, 160, scrollable: _pageScroll());
  }
  await tester.ensureVisible(text);
  await waitFor(tester, text.hitTestable());
  await tester.tap(text.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('loads the bundled curriculum using native secure storage', (
    tester,
  ) async {
    app.main();
    await waitFor(tester, find.text('Build your working English'));
    expect(find.text('Trade Vocabulary Cards'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'reloads the review schedule, appearance, and language from encrypted Hive',
    (tester) async {
      final folder = await Directory.systemTemp.createTemp('vocabulary-flow-');
      Hive.init(folder.path);
      final key = Hive.generateSecureKey();
      Future<Box<Map<dynamic, dynamic>>> open() =>
          Hive.openBox<Map<dynamic, dynamic>>(
            'integration_study',
            encryptionCipher: HiveAesCipher(key),
            crashRecovery: false,
          );
      var box = await open();
      addTearDown(() async {
        await box.close();
        await folder.delete(recursive: true);
      });
      await tester.pumpWidget(createTestApp(HiveStudyRepository(box)));
      await waitFor(tester, find.text('Build your working English'));
      await tap(tester, 'Start review');
      await tap(tester, 'Show answer');
      expect(find.text(backup.translation), findsOneWidget);
      await tap(tester, 'Again');
      await waitFor(tester, find.text('Card 2 of 2'));
      await tap(tester, 'Show answer');
      await tap(tester, 'Good');
      await waitFor(tester, find.text('Review complete'));
      expect(find.text('You reviewed 2 cards.'), findsOneWidget);
      await tap(tester, 'Back to decks');
      await tap(tester, 'Settings');
      await tap(tester, 'Dark');
      await tap(tester, 'Türkçe');
      await waitFor(tester, find.text('Ayarlar'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      await box.close();
      box = await open();
      final restored = HiveStudyRepository(box);
      final saved = await restored.load() as StudySuccess<StudySnapshot>;
      expect(saved.value.progress['patch']?.stage, 1);
      expect(saved.value.progress['backup']?.stage, 0);
      expect(saved.value.settings.language, 'tr');
      expect(saved.value.settings.theme, StudyTheme.dark);
      await tester.pumpWidget(createTestApp(restored));
      final title = find.text('Mesleki İngilizceni geliştir');
      await waitFor(tester, title);
      expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
      final deckCount = find.text('2 terim · 1 kart bekliyor');
      await tester.scrollUntilVisible(
        deckCount,
        160,
        scrollable: _pageScroll(),
      );
      expect(deckCount, findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
