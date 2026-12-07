import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/bootstrap.dart';
import 'core/study_theme.dart';
import 'features/study/presentation/study_providers.dart';
import 'l10n/app_localizations.dart';
import 'study_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudyStartup());
}

class StudyStartup extends StatefulWidget {
  const StudyStartup({this.load = bootstrapStudy, super.key});

  final Future<StudyDependencies> Function() load;

  @override
  State<StudyStartup> createState() => _StudyStartupState();
}

class _StudyStartupState extends State<StudyStartup> {
  late var _dependencies = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _dependencies,
    builder: (context, snapshot) {
      if (snapshot.data case final dependencies?) {
        return ProviderScope(
          overrides: [
            catalogProvider.overrideWithValue(dependencies.catalog),
            repositoryProvider.overrideWithValue(dependencies.repository),
          ],
          child: const StudyApp(),
        );
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: studyTheme(Brightness.light),
        darkTheme: studyTheme(Brightness.dark),
        home: Scaffold(
          body: Center(
            child: snapshot.hasError
                ? Builder(
                    builder: (context) {
                      final strings = AppLocalizations.of(context)!;
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              strings.readError,
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              onPressed: () {
                                final next = widget.load();
                                setState(() {
                                  _dependencies = next;
                                });
                              },
                              child: Text(strings.retry),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    },
  );
}
