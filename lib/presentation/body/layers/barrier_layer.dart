import 'dart:math';
import 'dart:ui';

import '../../theme/theme.dart';
import 'body_layer.dart';

/// Anillo de la barrera hematoencefálica cuando el cerebro está sellado.
class BarrierLayer extends BodyLayer {
  const BarrierLayer();

  static const _center = Offset(200, 62);

  @override
  LayerSpace get space => LayerSpace.body;

  @override
  void paint(Canvas c, Size size, BodyScene s) {
    if (!s.game.sealed) return;
    final t = s.time;
    final r = Rect.fromCenter(center: _center, width: 104, height: 86);
    c.drawOval(r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = AppColors.cure.withValues(alpha: .25 + .1 * sin(t * 2))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..color = AppColors.cure;
    const segs = 28;
    for (var i = 0; i < segs; i++) {
      c.drawArc(r, i / segs * 2 * pi + t * .15, 2 * pi / segs * .6, false, p);
    }
  }
}
