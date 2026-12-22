import 'dart:ui' show Color;

/// Colores de cada entidad del juego. El dominio solo conoce identificadores;
/// el aspecto vive aquí.
abstract final class Palette {
  static const Map<String, Color> organs = {
  'cer': Color(0xFFE89AAB),
  'gar': Color(0xFFDE7F86),
  'pul': Color(0xFFE0859C),
  'cor': Color(0xFFC4283F),
  'hig': Color(0xFF8E3A2C),
  'est': Color(0xFFDB9C7C),
  'baz': Color(0xFF7A2A4B),
  'pan': Color(0xFFE2B86A),
  'rin': Color(0xFF9B2F46),
  'int': Color(0xFFD69384),
  'vej': Color(0xFFD4AE57),
  'med': Color(0xFFF0D46A),
  'pie': Color(0xFFDDA88F),
  'mus': Color(0xFFB8425A),
  'hue': Color(0xFFE9DFCB),
  };

  static const Map<String, Color> routes = {
  'aire': Color(0xFF8FD0FF),
  'digest': Color(0xFFE9B86A),
  'sangre': Color(0xFFFF4357),
  'linfa': Color(0xFF7FF0C4),
  'nervio': Color(0xFFFFF06A),
  'orina': Color(0xFFE0A23C),
  'tejido': Color(0xFFFF9C80),
  };

  static const Map<String, Color> pathogens = {
  'virus': Color(0xFFC6FF3D),
  'bacteria': Color(0xFF4EE6FF),
  'hongo': Color(0xFFFFB23E),
  'parasito': Color(0xFFFF5FA8),
  };

  static Color organ(String id) => organs[id]!;
  static Color route(String id) => routes[id]!;
  static Color pathogen(String id) => pathogens[id]!;
}
