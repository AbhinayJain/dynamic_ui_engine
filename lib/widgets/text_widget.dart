import 'package:flutter/widgets.dart';

import '../core/registry/widget_registry.dart';

/// Builds a Flutter [Text] from descriptor: data.value, data.style (fontSize, color hex, fontWeight).
Widget buildTextWidget(DynamicBuildContext context) {
  final data = context.resolvedData;
  final value = data['value'] as String? ?? '';
  final styleMap = data['style'] as Map<String, dynamic>? ?? {};
  final style = _textStyleFromMap(styleMap);
  return Text(value, style: style);
}

TextStyle? _textStyleFromMap(Map<String, dynamic> map) {
  if (map.isEmpty) return null;
  double? fontSize = _toDouble(map['fontSize']);
  Color? color = _colorFrom(map['color']);
  FontWeight? fontWeight = _fontWeightFrom(map['fontWeight']);
  if (fontSize == null && color == null && fontWeight == null) return null;
  return TextStyle(
    fontSize: fontSize,
    color: color,
    fontWeight: fontWeight,
  );
}

double? _toDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

Color? _colorFrom(dynamic v) {
  if (v == null) return null;
  final s = v is String ? v : v.toString();
  if (s.startsWith('#')) {
    final hex = s.substring(1);
    if (hex.length == 6) {
      final r = int.parse(hex.substring(0, 2), radix: 16);
      final g = int.parse(hex.substring(2, 4), radix: 16);
      final b = int.parse(hex.substring(4, 6), radix: 16);
      return Color(0xFF000000 | (r << 16) | (g << 8) | b);
    }
    if (hex.length == 8) {
      final a = int.parse(hex.substring(0, 2), radix: 16);
      final r = int.parse(hex.substring(2, 4), radix: 16);
      final g = int.parse(hex.substring(4, 6), radix: 16);
      final b = int.parse(hex.substring(6, 8), radix: 16);
      return Color((a << 24) | (r << 16) | (g << 8) | b);
    }
  }
  return null;
}

FontWeight? _fontWeightFrom(dynamic v) {
  if (v == null) return null;
  if (v is String) {
    switch (v.toLowerCase()) {
      case 'bold':
        return FontWeight.bold;
      case 'normal':
      case 'w400':
        return FontWeight.normal;
      case 'w100':
        return FontWeight.w100;
      case 'w200':
        return FontWeight.w200;
      case 'w300':
        return FontWeight.w300;
      case 'w500':
        return FontWeight.w500;
      case 'w600':
        return FontWeight.w600;
      case 'w700':
        return FontWeight.w700;
      case 'w800':
        return FontWeight.w800;
      case 'w900':
        return FontWeight.w900;
    }
  }
  if (v is int && v >= 100 && v <= 900) {
    return FontWeight.values.firstWhere((w) => w.index == (v ~/ 100) - 1, orElse: () => FontWeight.normal);
  }
  return null;
}
