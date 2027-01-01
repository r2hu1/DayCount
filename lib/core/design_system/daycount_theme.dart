import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

class DayCountPalette {
  const DayCountPalette({
    required this.key,
    required this.name,
    required this.lightColor,
    required this.darkColor,
  });

  final String key;
  final String name;
  final Color lightColor;
  final Color darkColor;

  Color resolve(bool isDark) => isDark ? darkColor : lightColor;
}

/// Restrained, ink-like event accent palette designed for Paper and Ink.
const kDayCountPalettes = <DayCountPalette>[
  DayCountPalette(
    key: 'ink',
    name: 'Ink',
    lightColor: Color(0xFF1B1916),
    darkColor: Color(0xFFF1ECE2),
  ),
  DayCountPalette(
    key: 'vermilion',
    name: 'Vermilion',
    lightColor: Color(0xFFC8412B),
    darkColor: Color(0xFFF0704F),
  ),
  DayCountPalette(
    key: 'pine',
    name: 'Pine',
    lightColor: Color(0xFF2F5D50),
    darkColor: Color(0xFF8DBFAE),
  ),
  DayCountPalette(
    key: 'ink_blue',
    name: 'Ink blue',
    lightColor: Color(0xFF2B4C7E),
    darkColor: Color(0xFF9DB6DE),
  ),
  DayCountPalette(
    key: 'ochre',
    name: 'Ochre',
    lightColor: Color(0xFFA8761E),
    darkColor: Color(0xFFE0B25E),
  ),
  DayCountPalette(
    key: 'plum',
    name: 'Plum',
    lightColor: Color(0xFF6E3B5E),
    darkColor: Color(0xFFC79AB8),
  ),
  DayCountPalette(
    key: 'slate',
    name: 'Slate',
    lightColor: Color(0xFF4A5560),
    darkColor: Color(0xFFA7B1BB),
  ),
  DayCountPalette(
    key: 'clay',
    name: 'Clay',
    lightColor: Color(0xFF8C5A3C),
    darkColor: Color(0xFFD2A184),
  ),
];

/// Resolves both new Tear-off keys and legacy v1 palette keys cleanly.
DayCountPalette paletteForKey(String key) {
  final normalized = switch (key) {
    'ocean' || 'sky' || 'indigo' => 'ink_blue',
    'coral' || 'terracotta' => 'vermilion',
    'emerald' || 'teal' || 'sage' => 'pine',
    'amber' => 'ochre',
    'rose' || 'violet' => 'plum',
    _ => key,
  };
  for (final p in kDayCountPalettes) {
    if (p.key == normalized) return p;
  }
  return kDayCountPalettes.first;
}

/// Returns the accent color warmed for Maintenance Since events approaching/past usual gap.
Color maintenanceAccentColor(DayCountTokens tokens, double? gapRatio) {
  if (gapRatio == null) return tokens.sinceTone;
  if (gapRatio >= 1.0) return tokens.warning;
  if (gapRatio >= 0.85) return tokens.warning;
  return tokens.sinceTone;
}

class DayCountTheme {
  static ThemeData buildLight({
    ColorScheme? dynamicScheme,
  }) {
    final tokens = dynamicScheme == null
        ? DayCountTokens.light
        : DayCountTokens.light.copyWith(
            background: dynamicScheme.surface,
            surface: dynamicScheme.surfaceContainerLowest,
            surfaceAlt: dynamicScheme.surfaceContainerLow,
            ink: dynamicScheme.onSurface,
            inkSecondary: dynamicScheme.onSurfaceVariant,
            hairline: dynamicScheme.outlineVariant,
            accent: dynamicScheme.primary,
            onAccent: dynamicScheme.onPrimary,
          );
    return _build(tokens, Brightness.light, dynamicScheme);
  }

  static ThemeData buildDark({
    bool trueBlack = false,
    ColorScheme? dynamicScheme,
  }) {
    final base = trueBlack ? DayCountTokens.oled : DayCountTokens.dark;
    final tokens = dynamicScheme == null
        ? base
        : base.copyWith(
            background: trueBlack ? base.background : dynamicScheme.surface,
            surface: trueBlack
                ? base.surface
                : dynamicScheme.surfaceContainerLow,
            surfaceAlt: trueBlack
                ? base.surfaceAlt
                : dynamicScheme.surfaceContainer,
            ink: dynamicScheme.onSurface,
            inkSecondary: dynamicScheme.onSurfaceVariant,
            hairline: dynamicScheme.outlineVariant,
            accent: dynamicScheme.primary,
            onAccent: dynamicScheme.onPrimary,
          );
    return _build(tokens, Brightness.dark, dynamicScheme);
  }

  static ThemeData _build(
    DayCountTokens tokens,
    Brightness brightness,
    ColorScheme? dynamicScheme,
  ) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.ink,
      onPrimary: tokens.background,
      secondary: tokens.accent,
      onSecondary: tokens.onAccent,
      error: tokens.error,
      onError: tokens.onAccent,
      surface: tokens.surface,
      onSurface: tokens.ink,
      onSurfaceVariant: tokens.inkSecondary,
      outline: tokens.hairline,
      outlineVariant: tokens.hairline,
      surfaceContainerLowest: tokens.background,
      surfaceContainerLow: tokens.surface,
      surfaceContainer: tokens.surfaceAlt,
      surfaceContainerHigh: tokens.surfaceAlt,
      surfaceContainerHighest: tokens.surfaceAlt,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.uiFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.background,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: const Color(0x00000000),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.hairline,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: tokens.surfaceAlt,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.heroRadius,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.hairline),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.hairline),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.ink, width: 1.5),
        ),
        hintStyle: AppTypography.bodyLarge(tokens.inkTertiary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.ink,
        contentTextStyle: AppTypography.bodyMedium(tokens.background),
        actionTextColor: tokens.accent,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius),
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.heroRadius),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
        dragHandleColor: tokens.hairline,
        dragHandleSize: const Size(32, 4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.background;
          return tokens.inkSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.ink;
          return tokens.surfaceAlt;
        }),
        trackOutlineColor: WidgetStateProperty.all(tokens.hairline),
      ),
      textTheme: TextTheme(
        headlineLarge: AppTypography.headlineLarge(tokens.ink),
        headlineSmall: AppTypography.headlineSmall(tokens.ink),
        titleMedium: AppTypography.titleMedium(tokens.ink),
        bodyLarge: AppTypography.bodyLarge(tokens.ink),
        bodyMedium: AppTypography.bodyMedium(tokens.inkSecondary),
        labelLarge: AppTypography.labelLarge(tokens.ink),
        labelSmall: AppTypography.labelCaps(tokens.inkSecondary),
      ),
    );
  }
}
