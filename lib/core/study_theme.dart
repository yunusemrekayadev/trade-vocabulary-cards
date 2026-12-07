import 'package:flutter/material.dart';

ThemeData studyTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xffa14126),
    brightness: brightness,
    primary: dark ? const Color(0xffffb59e) : const Color(0xff963b22),
    surface: dark ? const Color(0xff211c24) : const Color(0xfff9f5ee),
    surfaceContainer: dark ? const Color(0xff302936) : const Color(0xfff2eae3),
    primaryContainer: dark ? const Color(0xff4d2928) : const Color(0xfffadfce),
    onPrimaryContainer: dark
        ? const Color(0xffffdacf)
        : const Color(0xff522010),
    secondaryContainer: dark
        ? const Color(0xff383348)
        : const Color(0xffeae2f3),
    onSecondaryContainer: dark
        ? const Color(0xfff1e4ff)
        : const Color(0xff352844),
  );
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(backgroundColor: colors.surface),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xff2b2530) : const Color(0xfffffcf8),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
  );
}
