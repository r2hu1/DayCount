import 'package:material_ui/material_ui.dart';

/// Reference UI design tokens — matched tightly to the reference image.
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
  static const double xxxl = 40;
  static const double touch = 44;

  static const EdgeInsetsDirectional screenHorizontal =
      EdgeInsetsDirectional.symmetric(horizontal: screen);
}

class AppRadii {
  const AppRadii._();

  static const double tick = 1.5;
  static const double search = 14;
  static const double iconTile = 16;
  static const double filterPill = 17;
  static const double card = 20;
  static const double hero = 24;
  static const double sheet = 28;
  static const double widget = 28;
  static const double pill = 999;

  static final BorderRadius searchRadius = BorderRadius.circular(search);
  static final BorderRadius iconTileRadius = BorderRadius.circular(iconTile);
  static final BorderRadius filterPillRadius = BorderRadius.circular(filterPill);
  static final BorderRadius cardRadius = BorderRadius.circular(card);
  static final BorderRadius heroRadius = BorderRadius.circular(hero);
  static final BorderRadius widgetRadius = BorderRadius.circular(widget);
  static final BorderRadius pillRadius = BorderRadius.circular(pill);
  static const BorderRadius sheetTopRadius =
      BorderRadius.vertical(top: Radius.circular(sheet));
}

class AppMotion {
  const AppMotion._();

  static const Duration press = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration number = Duration(milliseconds: 400);
  static const Duration progress = Duration(milliseconds: 600);

  static const Curve easeOut = Curves.easeOut;
  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
}

class AppTypography {
  const AppTypography._();

  static const String family = 'Geist';

  static TextStyle displayXL(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 72,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: -2.0,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle displayL(Color color, {double? sizeOverride}) => TextStyle(
        fontFamily: family,
        fontSize: sizeOverride ?? 64,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: -2.0,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle heroCount(Color color, {double? sizeOverride}) => TextStyle(
        fontFamily: family,
        fontSize: sizeOverride ?? 64,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: -2.0,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle gridCount(Color color, {double? sizeOverride}) => TextStyle(
        fontFamily: family,
        fontSize: sizeOverride ?? 34,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: -0.9,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle numberM(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.05,
        letterSpacing: -0.6,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle titleScreen(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 34,
        fontWeight: FontWeight.w600,
        height: 1.1,
        letterSpacing: -0.8,
        color: color,
      );

  static TextStyle titleBar(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle titleHero(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 17,
        fontWeight: FontWeight.w500,
        height: 1.25,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle titleGrid(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.25,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle titleRow(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle body(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );

  static TextStyle subtitle(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: color,
      );

  static TextStyle filterPill(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: color,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: color,
      );

  static TextStyle dateSmall(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.2,
        color: color,
      );

  static TextStyle unitHero(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 20,
        fontWeight: FontWeight.w500,
        height: 1.0,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle unitSmall(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.0,
        color: color,
      );

  static TextStyle tab(Color color, {bool selected = false}) => TextStyle(
        fontFamily: family,
        fontSize: 14,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        height: 1.2,
        color: color,
      );

  static TextStyle button(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: color,
      );
}

@immutable
class DayCountTokens extends ThemeExtension<DayCountTokens> {
  const DayCountTokens({
    required this.canvas,
    required this.card,
    required this.cardMuted,
    required this.ink,
    required this.black,
    required this.onBlack,
    required this.textSecondary,
    required this.textTertiary,
    required this.track,
    required this.hairline,
    required this.warning,
    required this.destructive,
    required this.scrim,
    required this.isDark,
  });

  final Color canvas;
  final Color card;
  final Color cardMuted;
  final Color ink;
  final Color black;
  final Color onBlack;
  final Color textSecondary;
  final Color textTertiary;
  final Color track;
  final Color hairline;
  final Color warning;
  final Color destructive;
  final Color scrim;
  final bool isDark;

  // Hero card ALWAYS stays light & pastel with dark ink in both Light & Dark themes (§1).
  static const Color heroMint = Color(0xFFC3E9DE);
  static const Color heroLavender = Color(0xFFD3DFF9);
  static const Color heroYellow = Color(0xFFF2EDBC);
  static const Color heroInk = Color(0xFF0A0A0A);
  static const Color heroBlack = Color(0xFF141316);
  static const Color heroSecondary = Color(0xFF4A4F52);
  static const Color heroTickEmpty = Color(0x26141316); // #141316 at 15% opacity

  // 8 curated icon-circle background swatches (§7).
  static const List<({String key, Color color})> iconSwatches = [
    (key: 'white', color: Color(0xFFFFFFFF)),
    (key: 'mint', color: Color(0xFFC3E9DE)),
    (key: 'lavender', color: Color(0xFFD3DFF9)),
    (key: 'yellow', color: Color(0xFFF2EDBC)),
    (key: 'blush', color: Color(0xFFF6D5D0)),
    (key: 'lilac', color: Color(0xFFE3D7F7)),
    (key: 'sage', color: Color(0xFFD9ECD2)),
    (key: 'black', color: Color(0xFF141316)),
  ];

  static Color iconBgForKey(String? key) {
    if (key == null) return const Color(0xFFFFFFFF);
    for (final s in iconSwatches) {
      if (s.key == key) return s.color;
    }
    return switch (key) {
      'emerald' || 'teal' => heroMint,
      'ocean' || 'indigo' || 'sky' => heroLavender,
      'amber' => heroYellow,
      'rose' || 'coral' || 'terracotta' => const Color(0xFFF6D5D0),
      'violet' => const Color(0xFFE3D7F7),
      'slate' => const Color(0xFFF1F0F3),
      _ => const Color(0xFFFFFFFF),
    };
  }

  static Color iconFgForBg(Color bg) {
    return bg.toARGB32() == 0xFF141316
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF0A0A0A);
  }

  static const light = DayCountTokens(
    canvas: Color(0xFFF5F4F7),
    card: Color(0xFFFFFFFF),
    cardMuted: Color(0xFFF1F0F3),
    ink: Color(0xFF0A0A0A),
    black: Color(0xFF141316),
    onBlack: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF7A7A7C),
    textTertiary: Color(0xFFAEB0B4),
    track: Color(0xFFEAEAEC),
    hairline: Color(0xFFEAEAEC),
    warning: Color(0xFFB8741A),
    destructive: Color(0xFFC8402F),
    scrim: Color(0x4D000000),
    isDark: false,
  );

  static const dark = DayCountTokens(
    canvas: Color(0xFF0B0B0C),
    card: Color(0xFF18181A),
    cardMuted: Color(0xFF222225),
    ink: Color(0xFFF5F5F7),
    black: Color(0xFFF5F5F7),
    onBlack: Color(0xFF0B0B0C),
    textSecondary: Color(0xFF8E8E93),
    textTertiary: Color(0xFF5A5A5F),
    track: Color(0xFF2A2A2D),
    hairline: Color(0xFF2A2A2D),
    warning: Color(0xFFE0A45A),
    destructive: Color(0xFFF08A78),
    scrim: Color(0x80000000),
    isDark: true,
  );

  @override
  DayCountTokens copyWith({
    Color? canvas,
    Color? card,
    Color? cardMuted,
    Color? ink,
    Color? black,
    Color? onBlack,
    Color? textSecondary,
    Color? textTertiary,
    Color? track,
    Color? hairline,
    Color? warning,
    Color? destructive,
    Color? scrim,
    bool? isDark,
  }) {
    return DayCountTokens(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      cardMuted: cardMuted ?? this.cardMuted,
      ink: ink ?? this.ink,
      black: black ?? this.black,
      onBlack: onBlack ?? this.onBlack,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      track: track ?? this.track,
      hairline: hairline ?? this.hairline,
      warning: warning ?? this.warning,
      destructive: destructive ?? this.destructive,
      scrim: scrim ?? this.scrim,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  DayCountTokens lerp(ThemeExtension<DayCountTokens>? other, double t) {
    if (other is! DayCountTokens) return this;
    return DayCountTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardMuted: Color.lerp(cardMuted, other.cardMuted, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      black: Color.lerp(black, other.black, t)!,
      onBlack: Color.lerp(onBlack, other.onBlack, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      track: Color.lerp(track, other.track, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension DayCountContextExt on BuildContext {
  DayCountTokens get dc =>
      Theme.of(this).extension<DayCountTokens>() ?? DayCountTokens.light;
}
