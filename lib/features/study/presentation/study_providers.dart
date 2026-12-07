import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/schedule.dart';
import '../domain/study_repository.dart';
import '../domain/vocabulary.dart';

final catalogProvider = Provider<VocabularyCatalog>(
  (_) => throw StateError('Provide the bundled vocabulary catalog at startup.'),
);
final repositoryProvider = Provider<StudyRepository>(
  (_) => throw StateError('Provide the local study repository at startup.'),
);
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);
final currentDayProvider = Provider<int>((ref) {
  final now = ref.watch(clockProvider)();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(midnight.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return studyDay(now);
});

final studyProvider = AsyncNotifierProvider<StudyController, StudySnapshot>(
  StudyController.new,
  retry: (_, _) => null,
);
final dueCardsProvider = Provider<AsyncValue<List<VocabularyCard>>>((ref) {
  final catalog = ref.watch(catalogProvider);
  final today = ref.watch(currentDayProvider);
  return ref
      .watch(studyProvider)
      .whenData(
        (snapshot) =>
            SpacedRepetition.due(catalog.cards, snapshot.progress, today),
      );
});

class StudyController extends AsyncNotifier<StudySnapshot> {
  final _savingCards = <String>{};
  bool _savingSettings = false;

  @override
  Future<StudySnapshot> build() async {
    final repo = ref.watch(repositoryProvider);
    return switch (await repo.load()) {
      StudySuccess(:final value) => value,
      StudyFailure(:final issue) => throw StudyStoreException(issue),
    };
  }

  Future<StudyResult<void>> rate(VocabularyCard card, RecallGrade grade) async {
    final current = state.value;
    if (current == null || !_savingCards.add(card.id)) {
      return const StudyFailure(StudyIssue.busy);
    }
    final progress = const SpacedRepetition().grade(
      current.progress[card.id],
      grade,
      ref.read(currentDayProvider),
    );
    try {
      final result = await ref
          .read(repositoryProvider)
          .saveProgress(card.id, progress);
      if (ref.mounted && result is StudySuccess<void>) {
        final latest = state.value ?? current;
        state = AsyncData(
          StudySnapshot(
            progress: Map.unmodifiable({...latest.progress, card.id: progress}),
            settings: latest.settings,
          ),
        );
      }
      return result;
    } finally {
      _savingCards.remove(card.id);
    }
  }

  Future<StudyResult<void>> setSettings(StudySettings settings) async {
    final current = state.value;
    if (current == null || _savingSettings) {
      return const StudyFailure(StudyIssue.busy);
    }
    _savingSettings = true;
    try {
      final result = await ref.read(repositoryProvider).saveSettings(settings);
      if (ref.mounted && result is StudySuccess<void>) {
        state = AsyncData(
          StudySnapshot(
            progress: (state.value ?? current).progress,
            settings: settings,
          ),
        );
      }
      return result;
    } finally {
      _savingSettings = false;
    }
  }
}
