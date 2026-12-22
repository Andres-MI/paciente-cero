import 'dart:math';
import 'dart:ui';

import '../../../domain/game.dart';
import '../geometry/anatomy.dart';
import 'body_layer.dart';

/// Resalta los órganos de entrada al empezar y el órgano seleccionado.
class HighlightLayer extends BodyLayer {
  const HighlightLayer();

  static const _selected = Color(0xFFFFFFFF);

  @override
  LayerSpace get space => LayerSpace.body;

  @override
  void paint(Canvas c, Size size, BodyScene s) {
    final g = s.game, pc = s.pathogenColor;
    for (final k in Anatomy.drawOrder) {
      final vis = s.anatomy.visible[k]!;
      if (g.phase == Phase.entry && entries.containsKey(k)) {
        final pulse = .5 + .5 * sin(s.time * 4);
        _outline(c, vis, pc.withValues(alpha: .35 * pulse), pc.withValues(alpha: .6 + .4 * pulse), 6, 1.6);
      }
      if (g.sel == k) _outline(c, vis, _selected.withValues(alpha: .3), _selected, 7, 1.8);
    }
  }

  void _outline(Canvas c, Path p, Color glow, Color line, double glowWidth, double lineWidth) {
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = glowWidth
      ..color = glow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth
      ..color = line);
  }
}
