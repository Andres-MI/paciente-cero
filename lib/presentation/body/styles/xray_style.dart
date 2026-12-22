import 'dart:math';
import 'dart:ui';

import '../geometry/anatomy.dart';
import 'body_style.dart';

/// Huesos que brillan y órganos en penumbra.
class XrayStyle extends BodyStyle {
  const XrayStyle();

  @override
  String get id => 'rayos';
  @override
  String get name => 'Radiografía';
  @override
  String get description => 'Huesos que brillan y órganos en penumbra.';

  static const _bgCenter = Color(0xFF14263A), _bg = Color(0xFF03070D);
  static const _bone = Color(0xFFEEF6FF), _boneShade = Color(0xFFB8CCE0), _tissue = Color(0xFFC4D6E8), _soft = Color(0xFFA9C4DC);

  @override
  void paintBackground(Canvas c, Size s, double t) {
    c.drawRect(Offset.zero & s,
        Paint()..shader = Gradient.radial(s.center(Offset.zero), max(s.width, s.height) * .7, const [_bgCenter, _bg]));
  }

  @override
  void paintAnatomy(Canvas c, Anatomy a) {
    c.drawPath(a.silhouette, Paint()
      ..color = _soft.withValues(alpha: .16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    c.drawPath(a.silhouette, Paint()..color = _soft.withValues(alpha: .07));
    for (final (k, p) in organParts(a)) {
      if (k == 'hue' || k == 'med') continue;
      final dense = k == 'cor' || k == 'hig' || k == 'baz' || k == 'rin';
      c.drawPath(p.path, Paint()..color = _tissue.withValues(alpha: k == 'mus' ? .05 : dense ? .2 : .1));
      c.drawPath(p.path, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8
        ..color = _tissue.withValues(alpha: .22));
    }
    final bones = [...a.parts['hue']!.map((p) => p.path), ...a.parts['med']!.map((p) => p.path), ...a.xray];
    for (final p in bones) {
      c.drawPath(p, Paint()
        ..color = _bone.withValues(alpha: .35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    }
    for (final p in bones) {
      final b = p.getBounds();
      c.drawPath(p, Paint()..shader = Gradient.linear(b.topLeft, b.bottomRight, [_bone.withValues(alpha: .95), _boneShade.withValues(alpha: .75)]));
    }
  }

  @override
  Color infectionColor(Color pathogen) => const Color(0xFFFFB347);

  @override
  void paintColony(Canvas c, Offset p, double r, Color ic) {
    c.drawCircle(p, r * 1.1, Paint()
      ..color = ic.withValues(alpha: .7)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .5 + .5));
  }
}
