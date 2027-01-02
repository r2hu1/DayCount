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

/// Pastel avatar fills only (§5.4); UI otherwise stays near-black, grey, and white.
const kDayCountPalettes = <DayCountPalette>[
  DayCountPalette(
    key: 'blue',
    name: 'Blue',
    lightColor: Color(0xFFC9E2EE),
    darkColor: Color(0xFF2A3B47),
  ),
  DayCountPalette(
    key: 'yellow',
    name: 'Yellow',
    lightColor: Color(0xFFE9EEC5),
    darkColor: Color(0xFF3D3F2A),
  ),
  DayCountPalette(
    key: 'lavender',
    name: 'Lavender',
    lightColor: Color(0xFFCAD1FA),
    darkColor: Color(0xFF2F3150),
  ),
  DayCountPalette(
    key: 'mint',
    name: 'Mint',
    lightColor: Color(0xFFC9EDE3),
    darkColor: Color(0xFF243F39),
  ),
];

/// Maps any legacy or new palette key to one of the four Reference UI pastel fills.
DayCountPalette paletteForKey(String key) {
  final normalized = switch (key) {
    'ocean' || 'sky' || 'ink_blue' || 'slate' => 'blue',
    'amber' || 'ochre' || 'clay' || 'terracotta' => 'yellow',
    'indigo' || 'rose' || 'violet' || 'plum' || 'coral' || 'vermilion' =>
      'lavender',
    'emerald' || 'teal' || 'sage' || 'pine' => 'mint',
    _ => key,
  };
  for (final p in kDayCountPalettes) {
    if (p.key == normalized) return p;
  }
  return kDayCountPalettes.first;
}

class DayCountTheme {
  static ThemeData buildLight() => _build(DayCountTokens.light, Brightness.light);

  static ThemeData buildDark({bool trueBlack = false}) =>
      _build(DayCountTokens.dark, Brightness.dark);

  static ThemeData _build(DayCountTokens tokens, Brightness brightness) {
    const transparent = Color(0x00000000);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.black,
      onPrimary: tokens.onBlack,
      secondary: tokens.ink,
      onSecondary: tokens.card,
      error: tokens.destructive,
      onError: tokens.onBlack,
      surface: tokens.card,
      onSurface: tokens.ink,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.hairline,
      outlineVariant: tokens.hairline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.family,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.canvas,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SmoothSlideTransitionsBuilder(),
          TargetPlatform.iOS: _SmoothSlideTransitionsBuilder(),
          TargetPlatform.macOS: _SmoothSlideTransitionsBuilder(),
        },
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: transparent,
      splashColor: transparent,
      hoverColor: transparent,
      focusColor: transparent,
      extensions: [tokens],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.black,
        contentTextStyle: AppTypography.body(tokens.onBlack),
        actionTextColor: tokens.onBlack,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.pillRadius),
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.canvas,
        modalBackgroundColor: tokens.canvas,
        modalBarrierColor: tokens.scrim,
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
        showDragHandle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardRadius),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        hintStyle: AppTypography.body(tokens.textTertiary),
      ),
    );
  }
}

class _SmoothSlideTransitionsBuilder extends PageTransitionsBuilder {
  const _SmoothSlideTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final secondary = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-0.08, 0),
      ).animate(secondary),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
          ),
        ),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
    );
  }
}
