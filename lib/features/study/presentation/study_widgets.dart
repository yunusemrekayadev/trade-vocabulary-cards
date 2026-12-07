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
  DeckTopic.technology => Icons.support_agent_outlined,
  DeckTopic.hospitality => Icons.hotel_outlined,
  DeckTopic.workshop => Icons.handyman_outlined,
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
          constraints: const BoxConstraints(maxWidth: 1010),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
            children: children,
          ),
        ),
      ),
    ),
  );
}

class StudyReadError extends ConsumerWidget {
  const StudyReadError({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(context.strings.readError),
      TextButton(
        onPressed: () => ref.invalidate(studyProvider),
        child: Text(context.strings.retry),
      ),
    ],
  );
}

class MissingDeckPage extends StatelessWidget {
  const MissingDeckPage({super.key});

  @override
  Widget build(BuildContext context) => StudyPage(
    title: context.strings.missing,
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: () => context.go('/'),
          child: Text(context.strings.done),
        ),
      ),
    ],
  );
}
