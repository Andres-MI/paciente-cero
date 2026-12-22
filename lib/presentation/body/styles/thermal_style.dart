import 'dart:math';
import 'dart:ui';

import '../geometry/anatomy.dart';
import 'body_style.dart';

/// El cuerpo visto con una cámara de infrarrojos: la infección es calor.
class ThermalStyle extends BodyStyle {
  const ThermalStyle();

  @override
  String get id => 'termica';
  @override
  String get name => 'Cámara térmica';
  @override
  String get description => 'La infección es calor; la fiebre tiñe todo el cuerpo.';

  static const _bgCenter = Color(0xFF120624), _bg = Color(0xFF05020B);
  static const _heat = [Color(0xFFFFD23F), Color(0xFFFF6A2B), Color(0xFFC2185B), Color(0xFF3A0D6B)];
  static const _hot = Color(0xFFFFE066), _warm = Color(0xFFFF5722), _edge = Color(0xFF2A0838), _muscle = Color(0xFFFF8A3D);

  @override
  void paintBackground(Canvas c, Size s, double t) {
    c.drawRect(Offset.zero & s,
        Paint()..shader = Gradient.radial(s.center(Offset.zero), max(s.width, s.height) * .7, const [_bgCenter, _bg]));
  }

  @override
  void paintAnatomy(Canvas c, Anatomy a) {
    c.drawPath(a.silhouette, Paint()
      ..shader = Gradient.radial(const Offset(200, 330), 360, _heat, const [0, .3, .62, 1])
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    for (final (k, p) in organParts(a)) {
      if (k == 'hue' || k == 'mus') continue;
      final b = p.path.getBounds();
      c.drawPath(p.path, Paint()
        ..shader = Gradient.radial(b.topLeft + Offset(b.width * .45, b.height * .4), max(b.width, b.height) * .8,
            [_hot.withValues(alpha: .6), _warm.withValues(alpha: .5)]));
      c.drawPath(p.path, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _edge.withValues(alpha: .5));
    }
    for (final p in a.parts['mus']!) {
      c.drawPath(p.path, Paint()..color = _muscle.withValues(alpha: .35));
    }
  }

  @override
  Color infectionColor(Color pathogen) => const Color(0xFFFFF59D);

  @override
  void paintColony(Canvas c, Offset p, double r, Color ic) {
    c.drawCircle(p, r * 1.35, Paint()
      ..color = ic.withValues(alpha: .65)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .5 + .5));
    c.drawCircle(p, r * .55, Paint()..color = const Color(0xFFFFFFFF));
  }
}
