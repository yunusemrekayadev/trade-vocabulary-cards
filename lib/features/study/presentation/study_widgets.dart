import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/vocabulary.dart';
import 'study_providers.dart';

extension StudyStrings on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this)!;
}

String topicTitle(AppLocalizations strings, DeckTopic topic) => switch (topic) {
  DeckTopic.technology => strings.itTitle,
  DeckTopic.hospitality => strings.hospitalityTitle,
  DeckTopic.workshop => strings.workshopTitle,
};

IconData topicIcon(DeckTopic topic) => switch (topic) {
  DeckTopic.technology => Icons.support_agent_rounded,
  DeckTopic.hospitality => Icons.room_service_rounded,
  DeckTopic.workshop => Icons.handyman_rounded,
};

class StudyPage extends StatelessWidget {
  const StudyPage({
    required this.title,
    required this.children,
    this.actions,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// A rounded, tinted square that holds an icon.
class IconBadge extends StatelessWidget {
  const IconBadge({
    required this.icon,
    required this.color,
    required this.background,
    this.size = 48,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(icon, color: color, size: size * 0.52),
  );
}

/// A section heading with an optional trailing widget.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {this.trailing, super.key});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?trailing,
      ],
    ),
  );
}

class StudyReadError extends ConsumerWidget {
  const StudyReadError({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            IconBadge(
              icon: Icons.cloud_off_rounded,
              color: colors.onErrorContainer,
              background: colors.errorContainer,
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(context.strings.readError)),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => ref.invalidate(studyProvider),
              child: Text(context.strings.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class MissingDeckPage extends StatelessWidget {
  const MissingDeckPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return StudyPage(
      title: context.strings.missing,
      children: [
        const SizedBox(height: 48),
        Center(
          child: IconBadge(
            icon: Icons.search_off_rounded,
            color: colors.onSecondaryContainer,
            background: colors.secondaryContainer,
            size: 72,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton.tonal(
            onPressed: () => context.go('/'),
            child: Text(context.strings.done),
          ),
        ),
      ],
    );
  }
}
