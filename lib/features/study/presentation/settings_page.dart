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
    final heading = Theme.of(context).textTheme.titleLarge;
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
                Text(s.theme, style: heading),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (theme, label) in [
                      (StudyTheme.system, s.system),
                      (StudyTheme.light, s.light),
                      (StudyTheme.dark, s.dark),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: settings.theme == theme,
                        onSelected: _saving
                            ? null
                            : (selected) {
                                if (selected) {
                                  _change(
                                    StudySettings(
                                      language: settings.language,
                                      theme: theme,
                                    ),
                                  );
                                }
                              },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(s.language, style: heading),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (language, label) in [
                      ('en', s.english),
                      ('tr', s.turkish),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: settings.language == language,
                        onSelected: _saving
                            ? null
                            : (selected) {
                                if (selected) {
                                  _change(
                                    StudySettings(
                                      language: language,
                                      theme: settings.theme,
                                    ),
                                  );
                                }
                              },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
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
