import 'package:flutter/material.dart';

import '../features/study/domain/schedule.dart';
import '../features/study/domain/vocabulary.dart';

/// Brand colors shared by the light and dark themes.
abstract final class StudyBrand {
  static const seed = Color(0xff0d9488);
  static const teal = Color(0xff0f766e);
  static const cyan = Color(0xff0891b2);
  static const deepTeal = Color(0xff134e4a);
  static const deepCyan = Color(0xff164e63);
}

/// A foreground color and its soft container.
typedef ToneColors = ({Color color, Color container});

/// Colors that Material's [ColorScheme] does not cover: the hero gradient,
/// one accent per deck topic and one tone per recall grade.
@immutable
class StudyPalette extends ThemeExtension<StudyPalette> {
  const StudyPalette({
    required this.heroGradient,
    required this.onHero,
    required this.technology,
    required this.hospitality,
    required this.workshop,
    required this.again,
    required this.hard,
    required this.good,
    required this.easy,
  });

  final Gradient heroGradient;
  final Color onHero;
  final ToneColors technology;
  final ToneColors hospitality;
  final ToneColors workshop;
  final ToneColors again;
  final ToneColors hard;
  final ToneColors good;
  final ToneColors easy;

  static const light = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [StudyBrand.teal, StudyBrand.cyan],
    ),
    onHero: Colors.white,
    technology: (color: Color(0xff2563eb), container: Color(0xffdbeafe)),
    hospitality: (color: Color(0xffdb2777), container: Color(0xfffce7f3)),
    workshop: (color: Color(0xffd97706), container: Color(0xfffef3c7)),
    again: (color: Color(0xffb91c1c), container: Color(0xfffee2e2)),
    hard: (color: Color(0xffb45309), container: Color(0xfffef3c7)),
    good: (color: Color(0xff047857), container: Color(0xffd1fae5)),
    easy: (color: Color(0xff1d4ed8), container: Color(0xffdbeafe)),
  );

  static const dark = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [StudyBrand.deepTeal, StudyBrand.deepCyan],
    ),
    onHero: Colors.white,
    technology: (color: Color(0xff93c5fd), container: Color(0xff172554)),
    hospitality: (color: Color(0xfff9a8d4), container: Color(0xff4a1030)),
    workshop: (color: Color(0xfffcd34d), container: Color(0xff422006)),
    again: (color: Color(0xfffca5a5), container: Color(0xff450a0a)),
    hard: (color: Color(0xfffcd34d), container: Color(0xff422006)),
    good: (color: Color(0xff6ee7b7), container: Color(0xff064e3b)),
    easy: (color: Color(0xff93c5fd), container: Color(0xff172554)),
  );

  static StudyPalette of(BuildContext context) =>
      Theme.of(context).extension<StudyPalette>() ?? light;

  ToneColors topic(DeckTopic topic) => switch (topic) {
    DeckTopic.technology => technology,
    DeckTopic.hospitality => hospitality,
    DeckTopic.workshop => workshop,
  };

  ToneColors grade(RecallGrade grade) => switch (grade) {
    RecallGrade.again => again,
    RecallGrade.hard => hard,
    RecallGrade.good => good,
    RecallGrade.easy => easy,
  };

  @override
  StudyPalette copyWith() => this;

  @override
  StudyPalette lerp(StudyPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

ThemeData studyTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: StudyBrand.seed,
    brightness: brightness,
    primary: dark ? const Color(0xff5eead4) : StudyBrand.teal,
    onPrimary: dark ? const Color(0xff042f2e) : Colors.white,
    surface: dark ? const Color(0xff0b1312) : const Color(0xfff5f8f7),
    onSurface: dark ? const Color(0xffe2ecea) : const Color(0xff0f1c1a),
    onSurfaceVariant: dark ? const Color(0xff9bb0ac) : const Color(0xff52625f),
    surfaceContainerLowest: dark ? const Color(0xff080f0e) : Colors.white,
    surfaceContainerLow: dark
        ? const Color(0xff111b1a)
        : const Color(0xfffbfdfc),
    surfaceContainer: dark ? const Color(0xff16211f) : const Color(0xffedf3f1),
    surfaceContainerHigh: dark
        ? const Color(0xff1c2826)
        : const Color(0xffe5edeb),
    surfaceContainerHighest: dark
        ? const Color(0xff23302e)
        : const Color(0xffdde7e4),
    outlineVariant: dark ? const Color(0xff263533) : const Color(0xffdbe5e2),
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colors,
  );
  final text = base.textTheme;
  final rounded16 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  return base.copyWith(
    scaffoldBackgroundColor: colors.surface,
    extensions: [dark ? StudyPalette.dark : StudyPalette.light],
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelLarge: text.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge?.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: rounded16,
        textStyle: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: rounded16,
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: rounded16,
        textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, 48),
        side: BorderSide(color: colors.outlineVariant),
        selectedBackgroundColor: colors.primaryContainer,
        selectedForegroundColor: colors.onPrimaryContainer,
        textStyle: text.labelLarge,
        shape: rounded16,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      prefixIconColor: colors.onSurfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      shape: const RoundedRectangleBorder(side: BorderSide.none),
      collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      iconColor: colors.primary,
      collapsedIconColor: colors.onSurfaceVariant,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.surfaceContainerHighest,
      linearMinHeight: 8,
      borderRadius: BorderRadius.circular(8),
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
  );
}
