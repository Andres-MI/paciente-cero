
import 'package:material_ui/material_ui.dart';

import '../../../domain/game.dart';
import '../../theme/theme.dart';
import '../layout/body_layout.dart';
import 'body_layer.dart';
import 'text_cache.dart';

/// Etiquetas laterales con el nombre del órgano y su barra de progreso.
class LabelsLayer extends BodyLayer {
  const LabelsLayer();

  static const _destroyed = Color(0xFFFF8796), _leader = Color(0xFF9FD6E0);
  static const _track = Color(0xFF17343C), _damage = Color(0xFF8A2D3C);

  @override
  LayerSpace get space => LayerSpace.canvas;

  @override
  void paint(Canvas c, Size size, BodyScene s) {
    final g = s.game, ic = s.infectionColor;
    const bw = BodyLayout.barWidth;
    for (final (k, left, y) in BodyLayout.labels) {
      final o = g.org[k]!;
      final col = o.d > .6 ? _destroyed : o.i > .01 ? ic : AppColors.mut;
      final tp = TextCache.get(organs[k]!.name, col, 16);
      tp.paint(c, Offset(left ? 8.0 : BodyLayout.width - 8 - tp.width, y - tp.height + 2));
      final bx = left ? 8.0 : BodyLayout.width - bw - 8;
      final a0 = BodyLayout.anchors[k]! + const Offset(BodyLayout.bodyX, 0);
      final selected = g.sel == k;
      c.drawLine(Offset(left ? bx + bw + 2 : bx - 2, y + 7), a0, Paint()
        ..color = (selected ? Colors.white : _leader).withValues(alpha: selected ? .7 : .22)
        ..strokeWidth = 1);
      c.drawCircle(a0, 2.4, Paint()..color = _leader.withValues(alpha: .6));
      final bar = RRect.fromRectAndRadius(Rect.fromLTWH(bx, y + 5, bw, 4), const Radius.circular(2));
      c.drawRRect(bar, Paint()..color = _track);
      c.save();
      c.clipRRect(bar);
      c.drawRect(Rect.fromLTWH(bx, y + 5, bw * o.d, 4), Paint()..color = _damage);
      c.drawRect(Rect.fromLTWH(bx + bw * o.d, y + 5, bw * o.i, 4), Paint()..color = ic);
      c.restore();
    }
  }
}
