import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trade_vocabulary_cards/features/study/data/hive_study_repository.dart';
import 'package:trade_vocabulary_cards/features/study/domain/schedule.dart';
import 'package:trade_vocabulary_cards/features/study/domain/study_repository.dart';

void main() {
  late Directory folder;
  late List<int> key;
  late Box<Map<dynamic, dynamic>> box;

  Future<Box<Map<dynamic, dynamic>>> open() =>
      Hive.openBox<Map<dynamic, dynamic>>(
        HiveStudyRepository.boxName,
        encryptionCipher: HiveAesCipher(key),
        crashRecovery: false,
      );

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('trade-cards-');
    Hive.init(folder.path);
    key = Hive.generateSecureKey();
    box = await open();
  });

  tearDown(() async {
    await Hive.close();
    await folder.delete(recursive: true);
  });

  test(
    'saves progress and settings, then opens encrypted data again',
    () async {
      final repository = HiveStudyRepository(box);
      final fresh =
          (await repository.load() as StudySuccess<StudySnapshot>).value;
      expect(fresh.progress, isEmpty);
      expect(fresh.settings.language, 'en');

      final grade = const SpacedRepetition().grade(
        null,
        RecallGrade.easy,
        21000,
      );
      expect(
        await repository.saveProgress('work-order', grade),
        isA<StudySuccess<void>>(),
      );
      expect(
        await repository.saveSettings(
          const StudySettings(language: 'tr', theme: StudyTheme.dark),
        ),
        isA<StudySuccess<void>>(),
      );
      final file = File(box.path!);
      await box.close();
      final bytes = latin1.decode(await file.readAsBytes());
      expect(bytes, isNot(contains('lastReviewDay')));
      expect(bytes, isNot(contains('language')));

      box = await open();
      final restored =
          (await HiveStudyRepository(box).load() as StudySuccess<StudySnapshot>)
              .value;
      expect(restored.progress['work-order']?.stage, 2);
      expect(restored.progress['work-order']?.dueDay, 21003);
      expect(restored.settings.language, 'tr');
      expect(restored.settings.theme, StudyTheme.dark);
    },
  );

  test(
    'malformed persisted data and invalid writes return typed failures',
    () async {
      final repository = HiveStudyRepository(box);
      final grade = const SpacedRepetition().grade(
        null,
        RecallGrade.good,
        21000,
      );
      expect(
        (await repository.saveProgress(
          'invalid:id',
          grade,
        ) as StudyFailure<void>).issue,
        StudyIssue.invalidData,
      );
      expect(
        (await repository.saveSettings(
          const StudySettings(language: 'invalid'),
        ) as StudyFailure<void>).issue,
        StudyIssue.invalidData,
      );
      await box.put('card:backup', {'version': 99});
      expect(
        (await repository.load() as StudyFailure<StudySnapshot>).issue,
        StudyIssue.invalidData,
      );
    },
  );
}
