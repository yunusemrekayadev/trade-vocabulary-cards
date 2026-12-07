import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_vocabulary_cards/features/study/domain/study_repository.dart';
import 'package:trade_vocabulary_cards/main.dart';

import 'support/fixtures.dart';

Future<void> select(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      140,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('recovers from a failed startup before opening the study app', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      StudyStartup(
        load: () async {
          if (++attempts == 1) {
            throw const StudyStoreException(StudyIssue.storage);
          }
          return (catalog: fixtureCatalog, repository: MemoryStudyRepository());
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Study data could not be loaded.'), findsOneWidget);
    await select(tester, find.text('Try again'));
    expect(find.text('Build your working English'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('reveals answers and completes a session on a compact screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 530));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = MemoryStudyRepository();
    await tester.pumpWidget(createTestApp(repository));
    await tester.pumpAndSettle();

    await select(tester, find.text('Start review'));
    expect(find.text('Card 1 of 2'), findsOneWidget);
    expect(find.text('Yedek'), findsNothing);
    await select(tester, find.text('Show answer'));
    expect(find.text('Yedek'), findsOneWidget);
    await select(tester, find.text('Again'));
    expect(find.text('Card 2 of 2'), findsOneWidget);
    await select(tester, find.text('Show answer'));
    await select(tester, find.text('Good'));

    expect(find.text('Review complete'), findsOneWidget);
    expect(find.textContaining('1 card is still due'), findsOneWidget);
    expect(repository.snapshot.progress['backup']!.attempts, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('keeps the current card after a failed save and supports retry', (
    tester,
  ) async {
    final repository = MemoryStudyRepository()..failRating = true;
    await tester.pumpWidget(createTestApp(repository));
    await tester.pumpAndSettle();
    await select(tester, find.text('Start review'));
    await select(tester, find.text('Show answer'));
    await select(tester, find.text('Good'));
    expect(find.text('Card 1 of 2'), findsOneWidget);
    expect(
      find.text('The change could not be saved. Try again.'),
      findsOneWidget,
    );
    expect(repository.snapshot.progress, isEmpty);

    repository.failRating = false;
    await select(tester, find.text('Good'));
    expect(find.text('Card 2 of 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('searches a deck by Turkish translation and expands an example', (
    tester,
  ) async {
    await tester.pumpWidget(createTestApp(MemoryStudyRepository()));
    await tester.pumpAndSettle();
    await select(tester, find.text('IT Support'));
    await tester.enterText(find.byType(TextField), 'yama');
    await tester.pumpAndSettle();
    expect(find.text('Backup'), findsNothing);
    await select(tester, find.text('Patch'));
    expect(find.text(patch.example), findsOneWidget);
    expect(find.text('New'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'unmatched');
    await tester.pumpAndSettle();
    expect(find.text('No matching terms'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('updates interface language and theme through the repository', (
    tester,
  ) async {
    final repository = MemoryStudyRepository();
    await tester.pumpWidget(createTestApp(repository));
    await tester.pumpAndSettle();
    await select(tester, find.widgetWithText(TextButton, 'Settings'));
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    await select(tester, find.text('Dark'));
    expect(repository.snapshot.settings.theme, StudyTheme.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await select(tester, find.text('Türkçe'));
    expect(find.text('Ayarlar'), findsOneWidget);
    expect(repository.snapshot.settings.language, 'tr');
    await select(tester, find.text('English'));
    await select(tester, find.text('Light'));
    expect(find.text('Settings'), findsOneWidget);
    expect(repository.snapshot.settings.language, 'en');
    expect(repository.snapshot.settings.theme, StudyTheme.light);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('supports retry after a database read fails', (tester) async {
    final repository = MemoryStudyRepository()..failRead = true;
    await tester.pumpWidget(createTestApp(repository));
    await tester.pumpAndSettle();
    expect(find.text('Study data could not be loaded.'), findsOneWidget);
    repository.failRead = false;
    await select(tester, find.text('Try again'));
    expect(find.text('Build your working English'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
