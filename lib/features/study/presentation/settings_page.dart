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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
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
                _SettingsSection(
                  icon: Icons.palette_rounded,
                  title: s.theme,
                  child: SegmentedButton<StudyTheme>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: StudyTheme.system,
                        icon: const Icon(Icons.brightness_auto_rounded),
                        label: Text(s.system),
                      ),
                      ButtonSegment(
                        value: StudyTheme.light,
                        icon: const Icon(Icons.light_mode_rounded),
                        label: Text(s.light),
                      ),
                      ButtonSegment(
                        value: StudyTheme.dark,
                        icon: const Icon(Icons.dark_mode_rounded),
                        label: Text(s.dark),
                      ),
                    ],
                    selected: {settings.theme},
                    onSelectionChanged: _saving
                        ? null
                        : (selection) => _change(
                            StudySettings(
                              language: settings.language,
                              theme: selection.single,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsSection(
                  icon: Icons.translate_rounded,
                  title: s.language,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: 'en', label: Text(s.english)),
                      ButtonSegment(value: 'tr', label: Text(s.turkish)),
                    ],
                    selected: {settings.language},
                    onSelectionChanged: _saving
                        ? null
                        : (selection) => _change(
                            StudySettings(
                              language: selection.single,
                              theme: settings.theme,
                            ),
                          ),
                  ),
                ),
                if (_saving) ...[
                  const SizedBox(height: 14),
                  const LinearProgressIndicator(),
                ],
                if (_failed) ...[
                  const SizedBox(height: 14),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      s.saveError,
                      style: TextStyle(color: colors.error),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.offline,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ];
            },
          ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: icon,
                  color: colors.onPrimaryContainer,
                  background: colors.primaryContainer,
                  size: 40,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}
