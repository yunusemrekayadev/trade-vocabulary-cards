import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/study_theme.dart';
import 'features/study/domain/study_repository.dart';
import 'features/study/presentation/deck_pages.dart';
import 'features/study/presentation/review_page.dart';
import 'features/study/presentation/settings_page.dart';
import 'features/study/presentation/study_providers.dart';
import 'features/study/presentation/study_widgets.dart';
import 'l10n/app_localizations.dart';

class StudyApp extends ConsumerStatefulWidget {
  const StudyApp({super.key});

  @override
  ConsumerState<StudyApp> createState() => _StudyAppState();
}

class _StudyAppState extends ConsumerState<StudyApp>
    with WidgetsBindingObserver {
  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const DailyStudyPage()),
      GoRoute(
        path: '/deck/:deckId',
        builder: (_, state) {
          final deck = ref
              .read(catalogProvider)
              .findDeck(state.pathParameters['deckId']!);
          return deck == null ? const MissingDeckPage() : DeckPage(deck: deck);
        },
      ),
      GoRoute(path: '/review', builder: (_, _) => const ReviewPage()),
      GoRoute(
        path: '/review/:deckId',
        builder: (_, state) {
          final deck = ref
              .read(catalogProvider)
              .findDeck(state.pathParameters['deckId']!);
          return deck == null
              ? const MissingDeckPage()
              : ReviewPage(deck: deck);
        },
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    ],
    errorBuilder: (_, _) => const MissingDeckPage(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(currentDayProvider);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(
      studyProvider.select((state) => state.value?.settings),
    );
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.strings.appTitle,
      routerConfig: _router,
      locale: Locale(settings?.language ?? 'en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: studyTheme(Brightness.light),
      darkTheme: studyTheme(Brightness.dark),
      themeMode: switch (settings?.theme) {
        StudyTheme.light => ThemeMode.light,
        StudyTheme.dark => ThemeMode.dark,
        _ => ThemeMode.system,
      },
    );
  }
}
