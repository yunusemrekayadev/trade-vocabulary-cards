import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/study_repository.dart';
import 'study_providers.dart';
import 'study_widgets.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _change(StudySettings settings) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final result = await ref.read(studyProvider.notifier).setSettings(settings);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = result is StudyFailure<void>;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return StudyPage(
      title: s.settings,
      children: ref
          .watch(studyProvider)
          .when(
            loading: () => [const LinearProgressIndicator()],
            error: (_, _) => [const StudyReadError()],
            data: (state) {
              final settings = state.settings;
              return [
                InputDecorator(
                  decoration: InputDecoration(labelText: s.language),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: settings.language,
                      items: [
                        DropdownMenuItem(value: 'en', child: Text(s.english)),
                        DropdownMenuItem(value: 'tr', child: Text(s.turkish)),
                      ],
                      onChanged: _saving
                          ? null
                          : (language) {
                              if (language != null) {
                                _change(
                                  StudySettings(
                                    language: language,
                                    theme: settings.theme,
                                  ),
                                );
                              }
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                InputDecorator(
                  decoration: InputDecoration(labelText: s.theme),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<StudyTheme>(
                      isExpanded: true,
                      value: settings.theme,
                      items: [
                        DropdownMenuItem(
                          value: StudyTheme.system,
                          child: Text(s.system),
                        ),
                        DropdownMenuItem(
                          value: StudyTheme.light,
                          child: Text(s.light),
                        ),
                        DropdownMenuItem(
                          value: StudyTheme.dark,
                          child: Text(s.dark),
                        ),
                      ],
                      onChanged: _saving
                          ? null
                          : (theme) {
                              if (theme != null) {
                                _change(
                                  StudySettings(
                                    language: settings.language,
                                    theme: theme,
                                  ),
                                );
                              }
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(s.offline),
                if (_saving) const LinearProgressIndicator(),
                if (_failed)
                  Semantics(liveRegion: true, child: Text(s.saveError)),
              ];
            },
          ),
    );
  }
}
