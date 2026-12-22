import 'dart:ui';

import 'package:flutter/animation.dart' show Curves;

import '../../theme/color_utils.dart';
import '../../theme/palette.dart';
import '../layout/body_layout.dart';
import 'body_layer.dart';

/// Contagios en vuelo entre órganos.
class ParticlesLayer extends BodyLayer {
  const ParticlesLayer();

  @override
  LayerSpace get space => LayerSpace.body;

  @override
  void paint(Canvas c, Size size, BodyScene s) {
    for (final p in s.game.particles) {
      final u = ((s.game.clock - p.born) / .9).clamp(0.0, 1.0);
      final (m, _) = BodyLayout.routeCurve(p.from, p.to);
      final tg = m.getTangentForOffset(m.length * Curves.easeInOut.transform(u));
      if (tg == null) continue;
      final col = Palette.route(p.route);
      c.drawCircle(tg.position, 9, Paint()
        ..color = col.withValues(alpha: .35 * (1 - u * .5))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      c.drawCircle(tg.position, 3.4, Paint()..color = lighten(col, .5));
    }
  }
}
