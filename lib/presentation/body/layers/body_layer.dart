import 'dart:ui';

import '../../../domain/game.dart';
import '../geometry/anatomy.dart';
import '../styles/body_style.dart';

/// Todo lo que una capa necesita para pintarse en un fotograma.
class BodyScene {
  const BodyScene({
    required this.game,
    required this.anatomy,
    required this.style,
    required this.pathogenColor,
    required this.time,
  });

  final Game game;
  final Anatomy anatomy;
  final BodyStyle style;
  final Color pathogenColor;
  final double time;

  Color get infectionColor => style.infectionColor(pathogenColor);
}

/// Sistema de coordenadas en el que pinta una capa.
enum LayerSpace {
  /// Pantalla completa, sin escalar.
  screen,

  /// Lienzo lógico de 520 x 790 (cuerpo + etiquetas).
  canvas,

  /// Coordenadas del cuerpo (400 x 780).
  body,
}

/// Una capa del mapa. El pintor las dibuja en orden.
abstract class BodyLayer {
  const BodyLayer();

  LayerSpace get space;

  /// [size] es el tamaño del espacio de la capa.
  void paint(Canvas c, Size size, BodyScene scene);
}
