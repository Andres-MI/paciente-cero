import 'dart:math';
import 'dart:ui';

import '../geometry/anatomy.dart';
import 'body_layer.dart';

/// Infección y daño sobre cada órgano. El aspecto de las colonias lo pone el estilo.
class InfectionLayer extends BodyLayer {
  const InfectionLayer();

  static const _damage = Color(0xFF120608), _necrosis = Color(0xFF1A0B0D);

  @override
  LayerSpace get space => LayerSpace.body;

  @override
  void paint(Canvas c, Size size, BodyScene s) {
    final ic = s.infectionColor, t = s.time;
    for (final k in Anatomy.drawOrder) {
      final o = s.game.org[k]!;
      final vis = s.anatomy.visible[k]!;
      if (o.i > .005) {
        final pulse = .55 + .45 * sin(t * 3 + k.hashCode % 7);
        c.drawPath(vis, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = ic.withValues(alpha: min(1, o.i * 4) * .45 * pulse)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      }
      if (o.i <= 0 && o.d <= 0) continue;
      c.save();
      c.clipPath(vis);
      if (o.i > 0 && s.style.tintsInfectedOrgan) {
        c.drawPath(vis, Paint()..color = ic.withValues(alpha: min(.42, o.i * .5)));
      }
      final cols = s.anatomy.colonies[k]!;
      final grown = <(Offset, double)>[];
      for (var j = 0; j < cols.length; j++) {
        final (p, r) = cols[j];
        final th = j / cols.length;
        final gi = ((o.i - th * .85) * 5).clamp(0.0, 1.0);
        if (gi > 0) {
          final rr = r * gi * (.85 + .15 * sin(t * 2.2 + j));
          grown.add((p, rr));
          s.style.paintColony(c, p, rr, ic);
        }
        final gd = ((o.d - (1 - th) * .85) * 5).clamp(0.0, 1.0);
        if (gd > 0) {
          c.drawCircle(p + Offset(r * .3, -r * .2), r * gd * .9, Paint()..color = _necrosis.withValues(alpha: .75));
        }
      }
      if (o.i > 0) s.style.paintInfectedArea(c, vis.getBounds(), grown, o.i, ic);
      if (o.d > 0) c.drawPath(vis, Paint()..color = _damage.withValues(alpha: o.d * .6));
      c.restore();
    }
  }
}
