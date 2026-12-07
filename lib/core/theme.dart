import 'package:flutter/material.dart';

ThemeData pantryTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xff69426f),
    brightness: brightness,
    primary: dark ? const Color(0xffe4b9e7) : const Color(0xff673b70),
    surface: dark ? const Color(0xff1f1b23) : const Color(0xfffaf6f0),
    primaryContainer: dark ? const Color(0xff44324d) : const Color(0xffefe2f0),
    onPrimaryContainer: dark
        ? const Color(0xfff3def4)
        : const Color(0xff392540),
    tertiaryContainer: dark ? const Color(0xff4e3b25) : const Color(0xffffe7be),
    onTertiaryContainer: dark
        ? const Color(0xfffee5ba)
        : const Color(0xff503b15),
  );
  return ThemeData(
    colorScheme: colors,
    useMaterial3: true,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(backgroundColor: colors.surface),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xff29232e) : Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
  );
}
