import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_vocabulary_cards/features/study/domain/schedule.dart';
import 'package:trade_vocabulary_cards/features/study/domain/study_repository.dart';
import 'package:trade_vocabulary_cards/features/study/domain/vocabulary.dart';
import 'package:trade_vocabulary_cards/features/study/presentation/study_providers.dart';
import 'package:trade_vocabulary_cards/study_app.dart';

const backup = VocabularyCard(
  id: 'backup',
  term: 'Backup',
  translation: 'Yedek',
  example: 'Restore the backup before replacing the drive.',
);
const patch = VocabularyCard(
  id: 'patch',
  term: 'Patch',
  translation: 'Yama',
  example: 'Apply the patch to the test machine.',
);
const fixtureCatalog = VocabularyCatalog([
  VocabularyDeck(
    id: 'it-support',
    topic: DeckTopic.technology,
    cards: [backup, patch],
  ),
]);
final fixtureDay = DateTime(2027, 3, 15, 12);

Widget createTestApp(StudyRepository repository) => ProviderScope(
  overrides: [
    catalogProvider.overrideWithValue(fixtureCatalog),
    repositoryProvider.overrideWithValue(repository),
    clockProvider.overrideWithValue(() => fixtureDay),
  ],
  child: const StudyApp(),
);

class MemoryStudyRepository implements StudyRepository {
  StudySnapshot snapshot = const StudySnapshot();
  bool failRead = false;
  bool failRating = false;
  bool failSettings = false;

  @override
  Future<StudyResult<StudySnapshot>> load() async => failRead
      ? const StudyFailure(StudyIssue.storage)
      : StudySuccess(snapshot);

  @override
  Future<StudyResult<void>> saveProgress(
    String cardId,
    CardProgress progress,
  ) async {
    if (failRating) return const StudyFailure(StudyIssue.storage);
    snapshot = StudySnapshot(
      progress: {...snapshot.progress, cardId: progress},
      settings: snapshot.settings,
    );
    return const StudySuccess(null);
  }

  @override
  Future<StudyResult<void>> saveSettings(StudySettings settings) async {
    if (failSettings) return const StudyFailure(StudyIssue.storage);
    snapshot = StudySnapshot(progress: snapshot.progress, settings: settings);
    return const StudySuccess(null);
  }
}
