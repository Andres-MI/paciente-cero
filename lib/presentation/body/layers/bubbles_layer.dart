import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../theme/color_utils.dart';
import '../layout/body_layout.dart';
import 'body_layer.dart';
import 'text_cache.dart';

/// Burbujas de ADN para recoger.
class BubblesLayer extends BodyLayer {
  const BubblesLayer();

  static const _text = Color(0xFF07161B);

  @override
  LayerSpace get space => LayerSpace.body;

  @override
  void paint(Canvas c, Size size, BodyScene s) {
    final t = s.time, pc = s.pathogenColor;
    for (final b in s.game.bubbles) {
      final age = t - b.born;
      final grow = Curves.elasticOut.transform((age * 2.2).clamp(0.0, 1.0));
      final fade = age > 6 ? (7 - age).clamp(0.0, 1.0) : 1.0;
      final base = BodyLayout.bubblePosition(b);
      final pos = base + Offset(0, sin(t * 2 + base.dx) * 2.5);
      final r = BodyLayout.bubbleRadius * grow;
      if (r <= 0) continue;
      c.drawCircle(pos, r + 7, Paint()
        ..color = pc.withValues(alpha: .35 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
      c.drawCircle(pos, r, Paint()
        ..shader = RadialGradient(colors: [
          lighten(pc, .7).withValues(alpha: fade),
          pc.withValues(alpha: fade),
          darken(pc, .45).withValues(alpha: fade),
        ], stops: const [0, .45, 1], center: const Alignment(-.35, -.4), radius: .65)
            .createShader(Rect.fromCircle(center: pos, radius: r)));
      c.drawCircle(pos, r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: .8 * fade));
      c.drawOval(Rect.fromCenter(center: pos - Offset(r * .3, r * .45), width: r * .8, height: r * .4),
          Paint()..color = Colors.white.withValues(alpha: .55 * fade));
      if (grow > .6) {
        final tp = TextCache.get('+${b.value}', _text, 14, weight: FontWeight.w700);
        tp.paint(c, pos - Offset(tp.width / 2, tp.height / 2 - 1));
      }
    }
  }
}
