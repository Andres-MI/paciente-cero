import 'package:material_ui/material_ui.dart';

/// Caché de textos ya maquetados para los pintores.
abstract final class TextCache {
  static final Map<String, TextPainter> _cache = {};

  static TextPainter get(String text, Color color, double size, {FontWeight weight = FontWeight.w500}) {
    return _cache.putIfAbsent('$text|${color.toARGB32()}|$size|${weight.value}', () {
      return TextPainter(
        text: TextSpan(
            text: text,
            style: TextStyle(fontFamily: 'Rubik', fontSize: size, color: color, fontVariations: [FontVariation('wght', weight.value.toDouble())])),
        textDirection: TextDirection.ltr,
      )..layout();
    });
  }
}
