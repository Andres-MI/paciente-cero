import 'dart:math';
import 'dart:ui';

import '../geometry/anatomy.dart';
import 'body_style.dart';

/// El cuerpo como un continente: órganos como regiones y la infección como
/// territorio conquistado.
class CampaignMapStyle extends BodyStyle {
  const CampaignMapStyle();

  @override
  String get id => 'mapa';
  @override
  String get name => 'Mapa de campaña';
  @override
  String get description => 'El cuerpo como un continente con regiones y fronteras.';

  static const _seaCenter = Color(0xFF16364D), _sea = Color(0xFF0A1A28), _isobath = Color(0xFF5A8FB0);
  static const _land = Color(0xFFCBBD92), _coast = Color(0xFFF4EAD0), _border = Color(0xFFF6EFD9), _ink = Color(0xFF6B5A3A);

  @override
  void paintBackground(Canvas c, Size s, double t) {
    final ctr = s.center(Offset.zero);
    c.drawRect(Offset.zero & s, Paint()..shader = Gradient.radial(ctr, max(s.width, s.height) * .7, const [_seaCenter, _sea]));
    final iso = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < 6; i++) {
      iso.color = _isobath.withValues(alpha: .16 - i * .022);
      final w = min(s.width, s.height) * (.42 + i * .16);
      c.drawOval(Rect.fromCenter(center: ctr, width: w, height: w * 1.5), iso);
    }
  }

  @override
  void paintAnatomy(Canvas c, Anatomy a) {
    final sil = a.silhouette;
    c.drawPath(sil, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = _isobath.withValues(alpha: .25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    c.drawPath(sil, Paint()..color = _land);
    c.drawPath(sil, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = _coast);
    paintDetails(c, a, tint: _ink, maxWidth: 1.2, alpha: .45);
    for (final (_, p) in organParts(a)) {
      c.drawPath(p.path, Paint()..color = Color.lerp(p.color, _land, .5)!);
    }
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = _border;
    for (final k in Anatomy.drawOrder) {
      if (k != 'pie') paintDashed(c, a.visible[k]!, dash);
    }
  }

  @override
  Color infectionColor(Color pathogen) => const Color(0xFFE63946);

  @override
  bool get tintsInfectedOrgan => false;

  @override
  void paintColony(Canvas c, Offset p, double r, Color ic) {}

  /// Rayado rojo sobre la zona que cubren las colonias crecidas.
  @override
  void paintInfectedArea(Canvas c, Rect bounds, List<(Offset, double)> colonies, double infection, Color ic) {
    if (colonies.isEmpty) return;
    final area = Path();
    for (final (p, r) in colonies) {
      area.addOval(Rect.fromCircle(center: p, radius: r * 1.6));
    }
    c.save();
    c.clipPath(area);
    c.drawRect(bounds, Paint()..color = ic.withValues(alpha: .35));
    final line = Paint()
      ..color = ic
      ..strokeWidth = 2.2;
    for (var x = bounds.left - bounds.height; x < bounds.right; x += 6) {
      c.drawLine(Offset(x, bounds.bottom), Offset(x + bounds.height, bounds.top), line);
    }
    c.restore();
  }
}
