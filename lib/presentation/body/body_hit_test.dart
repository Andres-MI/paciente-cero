import 'dart:ui';

import '../../domain/game.dart';
import 'geometry/anatomy.dart';
import 'layout/body_layout.dart';

/// Resultado de tocar el mapa.
sealed class BodyHit {
  const BodyHit();
}

class BubbleHit extends BodyHit {
  const BubbleHit(this.bubble);
  final Bubble bubble;
}

class OrganHit extends BodyHit {
  const OrganHit(this.organ);
  final String organ;
}

/// Averigua qué hay bajo un punto del lienzo lógico: burbujas, etiquetas y órganos, por ese orden.
BodyHit? hitTestBody(Game game, Offset canvasPoint) {
  final p = BodyFit.canvasToBody(canvasPoint);
  for (final b in game.bubbles.reversed) {
    if ((BodyLayout.bubblePosition(b) - p).distance < BodyLayout.bubbleHitRadius) return BubbleHit(b);
  }
  for (final (k, left, y) in BodyLayout.labels) {
    if (BodyLayout.labelHitBox(left, y).contains(canvasPoint)) return OrganHit(k);
  }
  final k = Anatomy.of(game.body).hit(p);
  return k == null ? null : OrganHit(k);
}
