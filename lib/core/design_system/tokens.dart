import 'package:material_ui/material_ui.dart';

/// Reference UI design tokens: soft grey canvas, white cards, huge Geist numerals, black pills.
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
  static const double touch = 48;

  static const EdgeInsetsDirectional screenHorizontal =
      EdgeInsetsDirectional.symmetric(horizontal: screen);
}

class AppRadii {
  const AppRadii._();

  static const double tick = 4;
  static const double statTile = 20;
  static const double card = 24;
  static const double hero = 28;
  static const double widget = 28;
  static const double sheet = 32;
  static const double pill = 999;

  static final BorderRadius statTileRadius = BorderRadius.circular(statTile);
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
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration number = Duration(milliseconds: 400);
  static const Duration progress = Duration(milliseconds: 600);

  static const Curve easeOut = Curves.easeOut;
  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve progressCurve = Curves.easeOutQuart;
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
        letterSpacing: -1.8,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle displayM(Color color, {double? sizeOverride}) => TextStyle(
        fontFamily: family,
        fontSize: sizeOverride ?? 56,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: -1.5,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle numberL(Color color, {double? sizeOverride}) => TextStyle(
        fontFamily: family,
        fontSize: sizeOverride ?? 40,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: -1.0,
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
        fontSize: 44,
        fontWeight: FontWeight.w600,
        height: 1.05,
        letterSpacing: -1.2,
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

  static TextStyle titleCard(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 22,
        fontWeight: FontWeight.w500,
        height: 1.2,
        letterSpacing: -0.3,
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
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: color,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: color,
      );

  static TextStyle unitLarge(Color color) => TextStyle(
        fontFamily: family,
        fontSize: 24,
        fontWeight: FontWeight.w500,
        height: 1.0,
        letterSpacing: -0.3,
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
        fontSize: 15,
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
    required this.tickUnfilledOnHero,
    required this.hairline,
    required this.positiveFill,
    required this.positiveText,
    required this.warning,
    required this.destructive,
    required this.meshMint,
    required this.meshLavender,
    required this.meshYellow,
    required this.heroUnitText,
    required this.avatarBlue,
    required this.avatarYellow,
    required this.avatarLavender,
    required this.avatarMint,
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
  final Color tickUnfilledOnHero;
  final Color hairline;
  final Color positiveFill;
  final Color positiveText;
  final Color warning;
  final Color destructive;
  final Color meshMint;
  final Color meshLavender;
  final Color meshYellow;
  final Color heroUnitText;
  final Color avatarBlue;
  final Color avatarYellow;
  final Color avatarLavender;
  final Color avatarMint;
  final Color scrim;
  final bool isDark;

  List<Color> get avatarPastels => [
        avatarBlue,
        avatarYellow,
        avatarLavender,
        avatarMint,
      ];

  Color avatarForIndex(int index) =>
      avatarPastels[index.abs() % avatarPastels.length];

  static const light = DayCountTokens(
    canvas: Color(0xFFF5F4F7),
    card: Color(0xFFFFFFFF),
    cardMuted: Color(0xFFF1F0F3),
    ink: Color(0xFF0A0A0B),
    black: Color(0xFF141316),
    onBlack: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF7A7A7C),
    textTertiary: Color(0xFFAEB0B4),
    track: Color(0xFFE7E6E9),
    tickUnfilledOnHero: Color(0xFFCDD3C6),
    hairline: Color(0xFFECEBEF),
    positiveFill: Color(0xFFE3F3EA),
    positiveText: Color(0xFF2E8B62),
    warning: Color(0xFFB8741A),
    destructive: Color(0xFFC8402F),
    meshMint: Color(0xFFC3E9DE),
    meshLavender: Color(0xFFD3DFF9),
    meshYellow: Color(0xFFF2EDBC),
    heroUnitText: Color(0xFF4A4F52),
    avatarBlue: Color(0xFFC9E2EE),
    avatarYellow: Color(0xFFE9EEC5),
    avatarLavender: Color(0xFFCAD1FA),
    avatarMint: Color(0xFFC9EDE3),
    scrim: Color(0x4D000000),
    isDark: false,
  );

  static const dark = DayCountTokens(
    canvas: Color(0xFF0E0E10),
    card: Color(0xFF1A1A1D),
    cardMuted: Color(0xFF222226),
    ink: Color(0xFFF5F4F7),
    black: Color(0xFFF5F4F7),
    onBlack: Color(0xFF0E0E10),
    textSecondary: Color(0xFFA1A1A6),
    textTertiary: Color(0xFF6E6E73),
    track: Color(0xFF2C2C30),
    tickUnfilledOnHero: Color(0xFF3A3F3C),
    hairline: Color(0xFF26262A),
    positiveFill: Color(0xFF1A3327),
    positiveText: Color(0xFF5CAB87),
    warning: Color(0xFFE0A45A),
    destructive: Color(0xFFF08A78),
    meshMint: Color(0xFF1F3B34),
    meshLavender: Color(0xFF232A45),
    meshYellow: Color(0xFF3A3A22),
    heroUnitText: Color(0xFFB8BEB9),
    avatarBlue: Color(0xFF2A3B47),
    avatarYellow: Color(0xFF3D3F2A),
    avatarLavender: Color(0xFF2F3150),
    avatarMint: Color(0xFF243F39),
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
    Color? tickUnfilledOnHero,
    Color? hairline,
    Color? positiveFill,
    Color? positiveText,
    Color? warning,
    Color? destructive,
    Color? meshMint,
    Color? meshLavender,
    Color? meshYellow,
    Color? heroUnitText,
    Color? avatarBlue,
    Color? avatarYellow,
    Color? avatarLavender,
    Color? avatarMint,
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
      tickUnfilledOnHero: tickUnfilledOnHero ?? this.tickUnfilledOnHero,
      hairline: hairline ?? this.hairline,
      positiveFill: positiveFill ?? this.positiveFill,
      positiveText: positiveText ?? this.positiveText,
      warning: warning ?? this.warning,
      destructive: destructive ?? this.destructive,
      meshMint: meshMint ?? this.meshMint,
      meshLavender: meshLavender ?? this.meshLavender,
      meshYellow: meshYellow ?? this.meshYellow,
      heroUnitText: heroUnitText ?? this.heroUnitText,
      avatarBlue: avatarBlue ?? this.avatarBlue,
      avatarYellow: avatarYellow ?? this.avatarYellow,
      avatarLavender: avatarLavender ?? this.avatarLavender,
      avatarMint: avatarMint ?? this.avatarMint,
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
      tickUnfilledOnHero:
          Color.lerp(tickUnfilledOnHero, other.tickUnfilledOnHero, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      positiveFill: Color.lerp(positiveFill, other.positiveFill, t)!,
      positiveText: Color.lerp(positiveText, other.positiveText, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      meshMint: Color.lerp(meshMint, other.meshMint, t)!,
      meshLavender: Color.lerp(meshLavender, other.meshLavender, t)!,
      meshYellow: Color.lerp(meshYellow, other.meshYellow, t)!,
      heroUnitText: Color.lerp(heroUnitText, other.heroUnitText, t)!,
      avatarBlue: Color.lerp(avatarBlue, other.avatarBlue, t)!,
      avatarYellow: Color.lerp(avatarYellow, other.avatarYellow, t)!,
      avatarLavender: Color.lerp(avatarLavender, other.avatarLavender, t)!,
      avatarMint: Color.lerp(avatarMint, other.avatarMint, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension DayCountContextExt on BuildContext {
  DayCountTokens get dc =>
      Theme.of(this).extension<DayCountTokens>() ?? DayCountTokens.light;
}
