import 'dart:ui';

import '../../../domain/game.dart';
import '../../theme/palette.dart';
import '../layout/body_layout.dart';
import 'body_layer.dart';

/// Rutas de contagio activas, con puntos que circulan.
class RoutesLayer extends BodyLayer {
  const RoutesLayer();

  @override
  LayerSpace get space => LayerSpace.body;

  @override
  void paint(Canvas c, Size size, BodyScene s) {
    final g = s.game;
    final dot = Paint();
    for (final (from, to, route) in edges) {
      if ((g.x.r[route] ?? 0) <= 0) continue;
      final blocked = (from == 'cer' || to == 'cer') && g.brainFactor(route) == 0;
      final (m, path) = BodyLayout.routeCurve(from, to);
      final col = Palette.route(route);
      c.drawPath(path, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = col.withValues(alpha: blocked ? .08 : .22));
      if (blocked) continue;
      dot.color = col.withValues(alpha: .75);
      for (var d = (s.time * 26) % 16; d < m.length; d += 16) {
        final tg = m.getTangentForOffset(d);
        if (tg != null) c.drawCircle(tg.position, 1.5, dot);
      }
    }
  }
}
