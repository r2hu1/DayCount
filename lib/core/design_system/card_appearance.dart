import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';

class CardGradientPreset {
  const CardGradientPreset({
    required this.key,
    required this.label,
    required this.colors,
    this.angleDeg = 135,
  });

  final String key;
  final String label;
  final List<Color> colors;
  final double angleDeg;
}

const List<CardGradientPreset> kCardGradientPresets = [
  CardGradientPreset(
    key: 'aurora',
    label: 'Aurora',
    colors: [Color(0xFFC3E9DE), Color(0xFFD3DFF9), Color(0xFFF2EDBC)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'sunset',
    label: 'Sunset',
    colors: [Color(0xFFFFD8C8), Color(0xFFF6C2C7), Color(0xFFE7CCF2)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'ocean',
    label: 'Ocean',
    colors: [Color(0xFFC9ECFF), Color(0xFFC7D9FF), Color(0xFFC3EFE5)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'meadow',
    label: 'Meadow',
    colors: [Color(0xFFD6EECF), Color(0xFFE9F0C8), Color(0xFFC8E9DE)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'dusk',
    label: 'Dusk',
    colors: [Color(0xFFE2D4F8), Color(0xFFF3D1DF), Color(0xFFD3DDF7)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'amber',
    label: 'Warm Glow',
    colors: [Color(0xFFFCEBC1), Color(0xFFFAD3B8), Color(0xFFF6C5BE)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'berry',
    label: 'Berry',
    colors: [Color(0xFF4B2E5B), Color(0xFF7D3C6B), Color(0xFFC85B7C)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'slate',
    label: 'Night Sky',
    colors: [Color(0xFF1A2238), Color(0xFF283A5E), Color(0xFF465E8A)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'midnight',
    label: 'Obsidian',
    colors: [Color(0xFF141316), Color(0xFF26262C), Color(0xFF3A3A44)],
    angleDeg: 135,
  ),
  CardGradientPreset(
    key: 'forest',
    label: 'Pine',
    colors: [Color(0xFF17362D), Color(0xFF25594A), Color(0xFF4D8B73)],
    angleDeg: 135,
  ),
];

const List<Color> kCustomGradientSwatches = [
  Color(0xFFFFFFFF),
  Color(0xFFF5F4F7),
  Color(0xFFC3E9DE),
  Color(0xFFD3DFF9),
  Color(0xFFF2EDBC),
  Color(0xFFF6D5D0),
  Color(0xFFE3D7F7),
  Color(0xFFD9ECD2),
  Color(0xFFFFC9A9),
  Color(0xFFFFA8B8),
  Color(0xFF9AC5F4),
  Color(0xFF8ED6C4),
  Color(0xFFC4B0FF),
  Color(0xFFFFE082),
  Color(0xFF3A3A44),
  Color(0xFF1A2238),
  Color(0xFF17362D),
  Color(0xFF4B2E5B),
  Color(0xFF7A1C1C),
  Color(0xFF141316),
];

@immutable
class CardAppearance {
  const CardAppearance({
    this.presetKey = 'none',
    this.customColors = const [Color(0xFFC3E9DE), Color(0xFFD3DFF9)],
    this.angleDeg = 135,
  });

  const CardAppearance.none() : this(presetKey: 'none');

  factory CardAppearance.preset(CardGradientPreset p) => CardAppearance(
        presetKey: p.key,
        customColors: p.colors,
        angleDeg: p.angleDeg,
      );

  final String presetKey;
  final List<Color> customColors;
  final double angleDeg;

  bool get isNone => presetKey == 'none';
  bool get isCustom => presetKey == 'custom';

  List<Color> get resolvedColors {
    if (isNone) return const [];
    if (isCustom) return customColors;
    for (final p in kCardGradientPresets) {
      if (p.key == presetKey) return p.colors;
    }
    return customColors;
  }

  double get resolvedAngleDeg {
    if (isCustom) return angleDeg;
    for (final p in kCardGradientPresets) {
      if (p.key == presetKey) return p.angleDeg;
    }
    return angleDeg;
  }

  static double _contrastRatio(double lumA, double lumB) {
    final lighter = math.max(lumA, lumB);
    final darker = math.min(lumA, lumB);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Returns high-contrast ink (`#FFFFFF` or `#141316`) for a single color.
  static Color inkForColor(Color bg) {
    final lum = bg.computeLuminance();
    final whiteContrast = _contrastRatio(1.0, lum);
    final darkContrast = _contrastRatio(
      lum,
      const Color(0xFF141316).computeLuminance(),
    );
    return whiteContrast >= darkContrast
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF141316);
  }

  /// Auto-picks dark or light ink by sampling 5 points across the actual
  /// interpolated gradient ramp and comparing WCAG contrast ratios.
  /// Works reliably for presets, Surprise, and mixed custom gradients.
  bool get isDarkGradient {
    final cols = resolvedColors;
    if (cols.isEmpty) return false;
    final darkLum = const Color(0xFF141316).computeLuminance();
    if (cols.length == 1) {
      final lum = cols.first.computeLuminance();
      return _contrastRatio(1.0, lum) >= _contrastRatio(lum, darkLum);
    }

    const samples = 5;
    double whiteScore = 0;
    double darkScore = 0;
    final segments = cols.length - 1;

    for (var i = 0; i < samples; i++) {
      final t = i / (samples - 1);
      final scaled = t * segments;
      final idx = scaled.floor().clamp(0, segments - 1);
      final localT = (scaled - idx).clamp(0.0, 1.0);
      final c = Color.lerp(cols[idx], cols[idx + 1], localT) ?? cols[idx];
      final lum = c.computeLuminance();
      whiteScore += _contrastRatio(1.0, lum);
      darkScore += _contrastRatio(lum, darkLum);
    }
    return whiteScore >= darkScore;
  }

  Color get primaryInk =>
      isDarkGradient ? const Color(0xFFFFFFFF) : const Color(0xFF141316);

  Color get secondaryInk =>
      isDarkGradient ? const Color(0xD9FFFFFF) : const Color(0xB8141316);

  Color get iconCircleBg =>
      isDarkGradient ? const Color(0x2EFFFFFF) : const Color(0xCCFFFFFF);

  Color get iconCircleFg => primaryInk;

  LinearGradient? toGradient() {
    final cols = resolvedColors;
    if (cols.length < 2) return null;
    final rad = resolvedAngleDeg * math.pi / 180.0;
    final dx = math.cos(rad);
    final dy = math.sin(rad);
    return LinearGradient(
      begin: Alignment(-dx, -dy),
      end: Alignment(dx, dy),
      colors: cols,
    );
  }

  static String settingKey(String eventId) => 'card_appearance_$eventId';

  String toJsonString() {
    return jsonEncode({
      'presetKey': presetKey,
      'colors': customColors.map((c) => c.toARGB32()).toList(),
      'angleDeg': angleDeg,
    });
  }

  static CardAppearance fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return const CardAppearance.none();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final presetKey = (map['presetKey'] as String?) ?? 'none';
      final angle = (map['angleDeg'] as num?)?.toDouble() ?? 135;
      final rawColors = map['colors'] as List<dynamic>?;
      final colors = rawColors == null || rawColors.length < 2
          ? const [Color(0xFFC3E9DE), Color(0xFFD3DFF9)]
          : rawColors.map((v) => Color((v as num).toInt())).toList();
      return CardAppearance(
        presetKey: presetKey,
        customColors: colors,
        angleDeg: angle,
      );
    } catch (_) {
      return const CardAppearance.none();
    }
  }

  CardAppearance copyWith({
    String? presetKey,
    List<Color>? customColors,
    double? angleDeg,
  }) {
    return CardAppearance(
      presetKey: presetKey ?? this.presetKey,
      customColors: customColors ?? this.customColors,
      angleDeg: angleDeg ?? this.angleDeg,
    );
  }
}

final allCardAppearancesProvider =
    Provider<Map<String, CardAppearance>>((ref) {
  final raw = ref.watch(settingsRawProvider).value ?? const <String, String>{};
  final map = <String, CardAppearance>{};
  raw.forEach((key, value) {
    if (key.startsWith('card_appearance_')) {
      final eventId = key.substring('card_appearance_'.length);
      final app = CardAppearance.fromJsonString(value);
      if (!app.isNone) map[eventId] = app;
    }
  });
  return map;
});
