import 'schedule.dart';

enum StudyTheme { system, light, dark }

class StudySettings {
  const StudySettings({this.language = 'en', this.theme = StudyTheme.system});
  final String language;
  final StudyTheme theme;
}

class StudySnapshot {
  const StudySnapshot({
    this.progress = const {},
    this.settings = const StudySettings(),
  });
  final Map<String, CardProgress> progress;
  final StudySettings settings;
}

enum StudyIssue { storage, invalidData, busy }

sealed class StudyResult<T> {
  const StudyResult();
}

final class StudySuccess<T> extends StudyResult<T> {
  const StudySuccess(this.value);
  final T value;
}

final class StudyFailure<T> extends StudyResult<T> {
  const StudyFailure(this.issue);
  final StudyIssue issue;
}

class StudyStoreException implements Exception {
  const StudyStoreException(this.issue);
  final StudyIssue issue;
}

abstract interface class StudyRepository {
  Future<StudyResult<StudySnapshot>> load();
  Future<StudyResult<void>> saveProgress(String cardId, CardProgress progress);
  Future<StudyResult<void>> saveSettings(StudySettings settings);
}
