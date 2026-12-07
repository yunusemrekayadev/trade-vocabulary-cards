import 'package:hive_ce/hive.dart';

import '../domain/schedule.dart';
import '../domain/study_repository.dart';

class HiveStudyRepository implements StudyRepository {
  const HiveStudyRepository(this.box);

  static const boxName = 'study_v1';
  static const _preferencesKey = 'preferences';
  static const _cardPrefix = 'card:';
  static final _validId = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  final Box<Map<dynamic, dynamic>> box;

  @override
  Future<StudyResult<StudySnapshot>> load() => _guard(() async {
    final progress = <String, CardProgress>{};
    for (final key in box.keys.whereType<String>()) {
      if (key.startsWith(_cardPrefix)) {
        final id = key.substring(_cardPrefix.length);
        if (!_validId.hasMatch(id)) {
          throw const StudyStoreException(StudyIssue.invalidData);
        }
        progress[id] = _decodeProgress(box.get(key));
      }
    }
    final settings = box.get(_preferencesKey);
    return StudySnapshot(
      progress: Map.unmodifiable(progress),
      settings: settings == null
          ? const StudySettings()
          : _decodeSettings(settings),
    );
  });

  @override
  Future<StudyResult<void>> saveProgress(
    String cardId,
    CardProgress progress,
  ) => _guard(() async {
    final row = <String, Object>{
      'version': 1,
      'dueDay': progress.dueDay,
      'stage': progress.stage,
      'attempts': progress.attempts,
      'lastReviewDay': progress.lastReviewDay,
    };
    if (!_validId.hasMatch(cardId)) {
      throw const StudyStoreException(StudyIssue.invalidData);
    }
    _decodeProgress(row);
    await box.put('$_cardPrefix$cardId', row);
  });

  @override
  Future<StudyResult<void>> saveSettings(StudySettings settings) =>
      _guard(() async {
        final row = <String, Object>{
          'version': 1,
          'language': settings.language,
          'theme': settings.theme.name,
        };
        _decodeSettings(row);
        await box.put(_preferencesKey, row);
      });

  CardProgress _decodeProgress(Map<dynamic, dynamic>? row) {
    if (row
        case {
          'version': 1,
          'dueDay': final int due,
          'stage': final int stage,
          'attempts': final int attempts,
          'lastReviewDay': final int reviewed,
        }
        when stage >= 0 &&
            stage <= SpacedRepetition.maxStage &&
            attempts > 0 &&
            due >= reviewed &&
            due - reviewed <= SpacedRepetition.intervals.last &&
            reviewed.abs() <= 365000 &&
            due.abs() <= 365000) {
      return CardProgress(
        dueDay: due,
        stage: stage,
        attempts: attempts,
        lastReviewDay: reviewed,
      );
    }
    throw const StudyStoreException(StudyIssue.invalidData);
  }

  StudySettings _decodeSettings(Map<dynamic, dynamic> row) {
    if (row case {
      'version': 1,
      'language': 'en' || 'tr',
      'theme': final String theme,
    }) {
      final mode = StudyTheme.values
          .where((choice) => choice.name == theme)
          .firstOrNull;
      if (mode != null) {
        return StudySettings(language: row['language'] as String, theme: mode);
      }
    }
    throw const StudyStoreException(StudyIssue.invalidData);
  }

  Future<StudyResult<T>> _guard<T>(Future<T> Function() work) async {
    try {
      return StudySuccess(await work());
    } on StudyStoreException catch (error) {
      return StudyFailure(error.issue);
    } on Exception {
      return const StudyFailure(StudyIssue.storage);
    }
  }
}
