import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'anatomy.dart' show lighten, darken;

/// Ilustración de cada tipo de patógeno.
class PathogenIcon extends StatelessWidget {
  const PathogenIcon(this.type, this.color, {super.key, this.size = 72, this.spin = 0});
  final String type;
  final Color color;
  final double size;
  final double spin;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _IconPainter(type, color, spin));
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.type, this.color, this.spin);
  final String type;
  final Color color;
  final double spin;

  Paint _fill(Offset c, double r) => Paint()
    ..shader = ui.Gradient.radial(c - Offset(r * .35, r * .4), r * 1.4,
        [lighten(color, .6), color, darken(color, .5)], const [0, .45, 1]);

  @override
  void paint(Canvas c, Size s) {
    final ctr = s.center(Offset.zero);
    final r = s.width * .3;
    c.drawCircle(ctr, r * 1.5, Paint()
      ..color = color.withValues(alpha: .18)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .5));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = lighten(color, .2)
      ..strokeWidth = s.width * .03;
    switch (type) {
      case 'virus':
        for (var i = 0; i < 12; i++) {
          final a = i / 12 * 2 * pi + spin;
          final d = Offset(cos(a), sin(a));
          c.drawLine(ctr + d * r, ctr + d * r * 1.45, stroke);
          c.drawCircle(ctr + d * r * 1.5, s.width * .045, _fill(ctr + d * r * 1.5, s.width * .05));
        }
        c.drawCircle(ctr, r, _fill(ctr, r));
        final hex = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = darken(color, .4).withValues(alpha: .5);
        for (var i = 0; i < 6; i++) {
          final a = i / 6 * 2 * pi + spin;
          c.drawLine(ctr, ctr + Offset(cos(a), sin(a)) * r * .95, hex);
        }
      case 'bacteria':
        c.save();
        c.translate(ctr.dx, ctr.dy);
        c.scale(.72);
        c.rotate(-.6 + spin * .2);
        final body = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: r * 2.6, height: r * 1.2), Radius.circular(r * .6));
        for (var i = 0; i < 3; i++) {
          final p = Path()..moveTo(r * 1.3, (i - 1) * r * .3);
          for (var x = 0.0; x <= 1; x += .1) {
            p.lineTo(r * 1.3 + x * r * 1.1, (i - 1) * r * .3 + sin(x * 9 + spin * 3) * r * .15);
          }
          c.drawPath(p, stroke..strokeWidth = s.width * .015);
        }
        c.drawRRect(body, _fill(Offset(-r * .3, 0), r * 1.3));
        c.drawRRect(body.deflate(r * .18), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = darken(color, .4).withValues(alpha: .4));
        c.restore();
      case 'hongo':
        final rnd = Random(4);
        final hy = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s.width * .035
          ..color = color;
        void br(Offset o, double a, double l, int d) {
          final e = o + Offset(cos(a), sin(a)) * l;
          c.drawLine(o, e, hy);
          if (d > 0) {
            br(e, a - .5 - rnd.nextDouble() * .3, l * .7, d - 1);
            br(e, a + .5 + rnd.nextDouble() * .3, l * .7, d - 1);
          } else {
            c.drawCircle(e, s.width * .045, _fill(e, s.width * .05));
          }
        }
        for (var i = 0; i < 4; i++) {
          br(ctr, i / 4 * 2 * pi + spin * .3, r * .7, 2);
        }
        c.drawCircle(ctr, r * .35, _fill(ctr, r * .4));
      default:
        final p = Path();
        final pts = <Offset>[];
        for (var i = 0; i <= 30; i++) {
          final u = i / 30;
          pts.add(ctr + Offset((u - .5) * r * 3, sin(u * 2 * pi * 1.2 + spin * 2) * r * .5));
        }
        p.moveTo(pts.first.dx, pts.first.dy);
        for (final o in pts.skip(1)) {
          p.lineTo(o.dx, o.dy);
        }
        c.drawPath(p, Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * .55
          ..color = darken(color, .3));
        c.drawPath(p, Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * .42
          ..color = color);
        c.drawPath(p.shift(Offset(0, -r * .08)), Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * .1
          ..color = lighten(color, .6).withValues(alpha: .7));
        c.drawCircle(pts.last, r * .08, Paint()..color = darken(color, .7));
    }
  }

  @override
  bool shouldRepaint(_IconPainter o) => o.spin != spin || o.color != color || o.type != type;
}
