import 'package:flutter/material.dart';

/// Brand and status colors that Material's [ColorScheme] has no slot for.
@immutable
class PantryPalette extends ThemeExtension<PantryPalette> {
  const PantryPalette({
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.fresh,
    required this.soon,
    required this.past,
    required this.pantry,
    required this.fridge,
    required this.freezer,
  });

  final Color heroStart;
  final Color heroEnd;
  final Color onHero;
  final Color fresh;
  final Color soon;
  final Color past;
  final Color pantry;
  final Color fridge;
  final Color freezer;

  static const light = PantryPalette(
    heroStart: Color(0xff0f766e),
    heroEnd: Color(0xff4d7c0f),
    onHero: Colors.white,
    fresh: Color(0xff15803d),
    soon: Color(0xffb45309),
    past: Color(0xffdc2626),
    pantry: Color(0xffc2410c),
    fridge: Color(0xff0369a1),
    freezer: Color(0xff4f46e5),
  );

  static const dark = PantryPalette(
    heroStart: Color(0xff115e59),
    heroEnd: Color(0xff3f6212),
    onHero: Color(0xfff0fdf4),
    fresh: Color(0xff4ade80),
    soon: Color(0xfffbbf24),
    past: Color(0xfff87171),
    pantry: Color(0xfffdba74),
    fridge: Color(0xff7dd3fc),
    freezer: Color(0xffa5b4fc),
  );

  LinearGradient get hero => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [heroStart, heroEnd],
  );

  @override
  PantryPalette copyWith({
    Color? heroStart,
    Color? heroEnd,
    Color? onHero,
    Color? fresh,
    Color? soon,
    Color? past,
    Color? pantry,
    Color? fridge,
    Color? freezer,
  }) => PantryPalette(
    heroStart: heroStart ?? this.heroStart,
    heroEnd: heroEnd ?? this.heroEnd,
    onHero: onHero ?? this.onHero,
    fresh: fresh ?? this.fresh,
    soon: soon ?? this.soon,
    past: past ?? this.past,
    pantry: pantry ?? this.pantry,
    fridge: fridge ?? this.fridge,
    freezer: freezer ?? this.freezer,
  );

  @override
  PantryPalette lerp(ThemeExtension<PantryPalette>? other, double t) {
    if (other is! PantryPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return PantryPalette(
      heroStart: mix(heroStart, other.heroStart),
      heroEnd: mix(heroEnd, other.heroEnd),
      onHero: mix(onHero, other.onHero),
      fresh: mix(fresh, other.fresh),
      soon: mix(soon, other.soon),
      past: mix(past, other.past),
      pantry: mix(pantry, other.pantry),
      fridge: mix(fridge, other.fridge),
      freezer: mix(freezer, other.freezer),
    );
  }
}

extension PantryThemeContext on BuildContext {
  PantryPalette get palette =>
      Theme.of(this).extension<PantryPalette>() ?? PantryPalette.light;
}

ThemeData pantryTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final palette = dark ? PantryPalette.dark : PantryPalette.light;
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xff0f766e),
    brightness: brightness,
    primary: dark ? const Color(0xff5eead4) : const Color(0xff0f766e),
    onPrimary: dark ? const Color(0xff003731) : Colors.white,
    primaryContainer: dark ? const Color(0xff134e48) : const Color(0xffccfbf1),
    onPrimaryContainer: dark
        ? const Color(0xffccfbf1)
        : const Color(0xff134e4a),
    secondary: dark ? const Color(0xffbef264) : const Color(0xff4d7c0f),
    tertiary: dark ? const Color(0xfffcd34d) : const Color(0xffb45309),
    tertiaryContainer: dark ? const Color(0xff4a3511) : const Color(0xfffef3c7),
    onTertiaryContainer: dark
        ? const Color(0xfffde68a)
        : const Color(0xff78350f),
    surface: dark ? const Color(0xff0f1514) : const Color(0xfff6f8f5),
    surfaceContainerLowest: dark ? const Color(0xff0a100f) : Colors.white,
    surfaceContainerLow: dark
        ? const Color(0xff151d1b)
        : const Color(0xffffffff),
    surfaceContainer: dark ? const Color(0xff1a2321) : const Color(0xffeef2ee),
    surfaceContainerHigh: dark
        ? const Color(0xff222c2a)
        : const Color(0xffe6ece7),
    surfaceContainerHighest: dark
        ? const Color(0xff2b3633)
        : const Color(0xffdde5df),
    outlineVariant: dark ? const Color(0xff2f3b38) : const Color(0xffdbe3dd),
  );
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  final base = ThemeData(
    colorScheme: colors,
    useMaterial3: true,
    brightness: brightness,
  );
  final text = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    labelLarge: base.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
  );
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: colors.surface,
    extensions: [palette],
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge?.copyWith(color: colors.onSurface),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: rounded,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: rounded,
        side: BorderSide(color: colors.outlineVariant),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: rounded, textStyle: text.labelLarge),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      elevation: 2,
      highlightElevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      extendedTextStyle: text.labelLarge,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: colors.outlineVariant),
      backgroundColor: colors.surfaceContainerLow,
      selectedColor: colors.primaryContainer,
      labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, 48),
        selectedBackgroundColor: colors.primaryContainer,
        selectedForegroundColor: colors.onPrimaryContainer,
        side: BorderSide(color: colors.outlineVariant),
        textStyle: text.labelLarge,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      headerBackgroundColor: colors.primary,
      headerForegroundColor: colors.onPrimary,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.primaryContainer,
      borderRadius: BorderRadius.circular(8),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: rounded,
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    listTileTheme: ListTileThemeData(shape: rounded),
  );
}
