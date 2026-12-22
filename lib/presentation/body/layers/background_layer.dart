import 'dart:ui';

import 'body_layer.dart';

/// Fondo del estilo actual.
class BackgroundLayer extends BodyLayer {
  const BackgroundLayer();

  @override
  LayerSpace get space => LayerSpace.screen;

  @override
  void paint(Canvas c, Size size, BodyScene s) => s.style.paintBackground(c, size, s.time);
}
