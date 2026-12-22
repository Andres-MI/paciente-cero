import 'dart:math';
import 'dart:ui';

import '../../theme/color_utils.dart';
import '../geometry/anatomy.dart';
import 'body_style.dart';

/// Piel de cristal y órganos con volumen sobre un escáner.
class TranslucentStyle extends BodyStyle {
  const TranslucentStyle();

  @override
  String get id => 'translucido';
  @override
  String get name => 'Anatomía translúcida';
  @override
  String get description => 'Piel de cristal y órganos con volumen sobre un escáner.';

  static const _bg = Color(0xFF050D10), _bgCenter = Color(0xFF0D2A33), _grid = Color(0xFF6FD3E6);
  static const _skin = Color(0xFFF2C9B4), _skinLow = Color(0xFFE0A88F), _halo = Color(0xFFFF9F8A), _rim = Color(0xFFFFE1D3);

  @override
  void paintBackground(Canvas c, Size s, double t) {
    final ctr = s.center(Offset.zero);
    c.drawRect(Offset.zero & s, Paint()..shader = Gradient.radial(ctr, max(s.width, s.height) * .7, const [_bgCenter, _bg]));
    final grid = Paint()
      ..color = _grid.withValues(alpha: .045)
      ..strokeWidth = 1;
    const step = 28.0;
    for (var x = (s.width / 2) % step; x < s.width; x += step) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), grid);
    }
    for (var y = (s.height / 2) % step; y < s.height; y += step) {
      c.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = _grid.withValues(alpha: .06);
    for (var i = 1; i <= 3; i++) {
      c.drawCircle(ctr, min(s.width, s.height) * .16 * i, ring);
    }
    final sy = (t * 60) % (s.height + 200) - 100;
    c.drawRect(Rect.fromLTWH(0, sy - 60, s.width, 120), Paint()
      ..shader = Gradient.linear(Offset(0, sy - 60), Offset(0, sy + 60),
          [_grid.withValues(alpha: 0), _grid.withValues(alpha: .05), _grid.withValues(alpha: 0)], const [0, .5, 1]));
  }

  @override
  void paintAnatomy(Canvas c, Anatomy a) {
    final sil = a.silhouette;
    c.drawPath(sil, Paint()
      ..color = _halo.withValues(alpha: .18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
    c.drawPath(sil, Paint()
      ..shader = Gradient.linear(Offset.zero, const Offset(0, 780), [_skin.withValues(alpha: .32), _skinLow.withValues(alpha: .2)]));
    c.save();
    c.clipPath(sil);
    c.drawPath(sil, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..color = _rim.withValues(alpha: .16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
    c.restore();
    c.drawPath(sil, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = _rim.withValues(alpha: .6));
    for (final k in Anatomy.drawOrder) {
      if (k != 'pie') {
        for (final p in a.parts[k]!) {
          paintVolume(c, p.path, p.color);
        }
      }
      for (final d in a.details[k] ?? const <Detail>[]) {
        c.drawPath(d.path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = d.width
          ..color = d.color);
      }
    }
  }

  /// Pieza con degradado, sombra interior, brillo y borde.
  static void paintVolume(Canvas c, Path p, Color base) {
    final b = p.getBounds();
    final hl = b.topLeft + Offset(b.width * .36, b.height * .3);
    c.drawPath(p, Paint()
      ..shader = Gradient.radial(hl, max(b.width, b.height) * .85, [lighten(base, .3), base, darken(base, .42)], const [0, .5, 1]));
    c.save();
    c.clipPath(p);
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = const Color(0x4D000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    if (b.width > 10 && b.height > 10) {
      c.drawOval(Rect.fromCenter(center: hl, width: b.width * .42, height: b.height * .22), Paint()
        ..color = const Color(0x33FFFFFF)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, min(b.width, b.height) * .08 + 1));
    }
    c.restore();
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9
      ..color = lighten(base, .45).withValues(alpha: .55));
  }
}
