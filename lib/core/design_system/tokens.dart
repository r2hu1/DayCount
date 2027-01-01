import 'package:material_ui/material_ui.dart';

/// Tear-off design tokens: Paper (light), Ink (dark), True Black (OLED).
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double screen = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double section = 32;
  static const double xxxl = 40;
  static const double touch = 48;
  static const double huge = 64;

  static const EdgeInsetsDirectional screenHorizontal =
      EdgeInsetsDirectional.symmetric(horizontal: screen);
  static const EdgeInsetsDirectional rowPadding =
      EdgeInsetsDirectional.symmetric(horizontal: screen, vertical: lg);
}

class AppRadii {
  const AppRadii._();

  static const double none = 0;
  static const double mark = 2;
  static const double input = 6;
  static const double button = 12;
  static const double tile = 12;
  static const double sheet = 20;
  static const double hero = 20;
  static const double widget = 28;
  static const double pill = 999;

  static final BorderRadius buttonRadius = BorderRadius.circular(button);
  static final BorderRadius inputRadius = BorderRadius.circular(input);
  static final BorderRadius heroRadius = BorderRadius.circular(hero);
  static final BorderRadius tileRadius = BorderRadius.circular(tile);
  static final BorderRadius widgetRadius = BorderRadius.circular(widget);
  static final BorderRadius sheetTopRadius =
      const BorderRadius.vertical(top: Radius.circular(sheet));
}

class AppMotion {
  const AppMotion._();

  static const Duration fast = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration emphasized = Duration(milliseconds: 360);
  static const Duration numberRoll = Duration(milliseconds: 420);
  static const Duration celebrate = Duration(milliseconds: 900);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Cubic(0.2, 0, 0, 1);
  static const Curve celebrateCurve = Curves.easeOutQuart;
}

class AppTypography {
  const AppTypography._();

  static const String displayFamily = 'Fraunces';
  static const String uiFamily = 'SchibstedGrotesk';

  static TextStyle displayCount(Color color, {double? scale}) => TextStyle(
        fontFamily: displayFamily,
        fontSize: scale ?? 96,
        fontWeight: FontWeight.w500,
        height: 0.95,
        letterSpacing: -2.0,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
        fontVariations: const [
          FontVariation('opsz', 48),
          FontVariation('wght', 520),
          FontVariation('SOFT', 50),
        ],
      );

  static TextStyle heroCount(Color color) => TextStyle(
        fontFamily: displayFamily,
        fontSize: 56,
        fontWeight: FontWeight.w500,
        height: 0.95,
        letterSpacing: -1.2,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
        fontVariations: const [
          FontVariation('opsz', 40),
          FontVariation('wght', 520),
          FontVariation('SOFT', 50),
        ],
      );

  static TextStyle gridCount(Color color) => TextStyle(
        fontFamily: displayFamily,
        fontSize: 48,
        fontWeight: FontWeight.w500,
        height: 1.0,
        letterSpacing: -0.8,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
        fontVariations: const [
          FontVariation('opsz', 36),
          FontVariation('wght', 520),
          FontVariation('SOFT', 50),
        ],
      );

  static TextStyle rowCount(Color color, {double? sizeOverride}) => TextStyle(
        fontFamily: displayFamily,
        fontSize: sizeOverride ?? 36,
        fontWeight: FontWeight.w500,
        height: 1.0,
        letterSpacing: -0.6,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
        fontVariations: const [
          FontVariation('opsz', 32),
          FontVariation('wght', 520),
          FontVariation('SOFT', 50),
        ],
      );

  static TextStyle headlineLarge(Color color) => TextStyle(
        fontFamily: displayFamily,
        fontSize: 32,
        fontWeight: FontWeight.w500,
        height: 1.1,
        letterSpacing: -0.4,
        color: color,
        fontVariations: const [
          FontVariation('opsz', 40),
          FontVariation('wght', 520),
        ],
      );

  static TextStyle headlineSmall(Color color) => TextStyle(
        fontFamily: uiFamily,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle titleMedium(Color color) => TextStyle(
        fontFamily: uiFamily,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: color,
      );

  static TextStyle bodyLarge(Color color) => TextStyle(
        fontFamily: uiFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color,
      );

  static TextStyle bodyMedium(Color color) => TextStyle(
        fontFamily: uiFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );

  static TextStyle labelLarge(Color color) => TextStyle(
        fontFamily: uiFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelCaps(Color color) => TextStyle(
        fontFamily: uiFamily,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 1.4,
        color: color,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontFamily: uiFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: 0.2,
        color: color,
      );
}

@immutable
class DayCountTokens extends ThemeExtension<DayCountTokens> {
  const DayCountTokens({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.hairline,
    required this.accent,
    required this.onAccent,
    required this.sinceTone,
    required this.untilTone,
    required this.warning,
    required this.error,
    required this.isDark,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color hairline;
  final Color accent;
  final Color onAccent;
  final Color sinceTone;
  final Color untilTone;
  final Color warning;
  final Color error;
  final bool isDark;

  static const light = DayCountTokens(
    background: Color(0xFFF6F2EA),
    surface: Color(0xFFFBF8F2),
    surfaceAlt: Color(0xFFEFEAE0),
    ink: Color(0xFF1B1916),
    inkSecondary: Color(0xFF5C564C),
    inkTertiary: Color(0xFF6E675C),
    hairline: Color(0xFFDDD6C8),
    accent: Color(0xFFC8412B),
    onAccent: Color(0xFFFFF8F0),
    sinceTone: Color(0xFF2F5D50),
    untilTone: Color(0xFF2B4C7E),
    warning: Color(0xFFA35A12),
    error: Color(0xFFA3301F),
    isDark: false,
  );

  static const dark = DayCountTokens(
    background: Color(0xFF161513),
    surface: Color(0xFF1E1C19),
    surfaceAlt: Color(0xFF26231F),
    ink: Color(0xFFF1ECE2),
    inkSecondary: Color(0xFFB3AB9E),
    inkTertiary: Color(0xFF9A9286),
    hairline: Color(0xFF34302A),
    accent: Color(0xFFF0704F),
    onAccent: Color(0xFF1B1916),
    sinceTone: Color(0xFF8DBFAE),
    untilTone: Color(0xFF9DB6DE),
    warning: Color(0xFFE0A45A),
    error: Color(0xFFF08A78),
    isDark: true,
  );

  static const oled = DayCountTokens(
    background: Color(0xFF000000),
    surface: Color(0xFF0C0B0A),
    surfaceAlt: Color(0xFF161412),
    ink: Color(0xFFF1ECE2),
    inkSecondary: Color(0xFFB3AB9E),
    inkTertiary: Color(0xFF9A9286),
    hairline: Color(0xFF2A2723),
    accent: Color(0xFFF0704F),
    onAccent: Color(0xFF1B1916),
    sinceTone: Color(0xFF8DBFAE),
    untilTone: Color(0xFF9DB6DE),
    warning: Color(0xFFE0A45A),
    error: Color(0xFFF08A78),
    isDark: true,
  );

  @override
  DayCountTokens copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? hairline,
    Color? accent,
    Color? onAccent,
    Color? sinceTone,
    Color? untilTone,
    Color? warning,
    Color? error,
    bool? isDark,
  }) {
    return DayCountTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      hairline: hairline ?? this.hairline,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      sinceTone: sinceTone ?? this.sinceTone,
      untilTone: untilTone ?? this.untilTone,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  DayCountTokens lerp(ThemeExtension<DayCountTokens>? other, double t) {
    if (other is! DayCountTokens) return this;
    return DayCountTokens(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      sinceTone: Color.lerp(sinceTone, other.sinceTone, t)!,
      untilTone: Color.lerp(untilTone, other.untilTone, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension DayCountContextExt on BuildContext {
  DayCountTokens get dc =>
      Theme.of(this).extension<DayCountTokens>() ?? DayCountTokens.light;
}
