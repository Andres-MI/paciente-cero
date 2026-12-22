import 'dart:math';
import 'dart:ui';

import '../../theme/color_utils.dart';
import '../geometry/anatomy.dart';
import 'body_style.dart';

/// Líneas de luz cian, como un monitor médico de ciencia ficción.
class HologramStyle extends BodyStyle {
  const HologramStyle();

  @override
  String get id => 'holograma';
  @override
  String get name => 'Holograma clínico';
  @override
  String get description => 'Líneas de luz cian, como un monitor médico de ciencia ficción.';

  static const _bg = Color(0xFF021018), _cyan = Color(0xFF39D0FF), _light = Color(0xFF8EEAFF), _magenta = Color(0xFFFF3BD4);

  @override
  void paintBackground(Canvas c, Size s, double t) {
    c.drawRect(Offset.zero & s, Paint()..color = _bg);
    final line = Paint()..color = _cyan.withValues(alpha: .05);
    for (var y = 0.0; y < s.height; y += 4) {
      c.drawRect(Rect.fromLTWH(0, y, s.width, 1), line);
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = _cyan.withValues(alpha: .1);
    final ctr = s.center(Offset.zero);
    for (var i = 1; i <= 3; i++) {
      final r = Rect.fromCircle(center: ctr, radius: min(s.width, s.height) * .17 * i);
      for (var a = 0.0; a < 2 * pi; a += .08) {
        c.drawArc(r, a + t * .05 * (i.isEven ? 1 : -1), .03, false, ring);
      }
    }
  }

  @override
  void paintAnatomy(Canvas c, Anatomy a) {
    final sil = a.silhouette;
    c.drawPath(sil, Paint()..color = _cyan.withValues(alpha: .05));
    c.drawPath(sil, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = _cyan.withValues(alpha: .45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    c.drawPath(sil, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = _light);
    paintDetails(c, a, tint: _cyan, maxWidth: 1.1, alpha: .35, skip: const {'pie'});
    for (final (k, p) in organParts(a)) {
      final faint = k == 'mus' || k == 'hue' || k == 'med';
      c.drawPath(p.path, Paint()..color = _cyan.withValues(alpha: faint ? .04 : .09));
      if (!faint) {
        c.drawPath(p.path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _cyan.withValues(alpha: .35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
      }
      c.drawPath(p.path, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = faint ? .7 : 1.1
        ..color = _light.withValues(alpha: faint ? .45 : .9));
    }
  }

  @override
  Color infectionColor(Color pathogen) => _magenta;

  @override
  void paintColony(Canvas c, Offset p, double r, Color ic) {
    c.drawCircle(p, r * .9, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = lighten(ic, .3));
    c.drawCircle(p, r * .32, Paint()..color = lighten(ic, .7));
  }
}
