import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../game/data.dart';
import '../game/engine.dart';
import 'anatomy.dart';
import 'theme.dart';

const double kW = 520, kH = 790, kBodyX = 60;

/// Transformación del lienzo lógico (520 x 790) al tamaño real.
class _Fit {
  final double s, ox, oy;
  _Fit(Size size)
      : s = min(size.width / kW, size.height / kH),
        ox = (size.width - kW * min(size.width / kW, size.height / kH)) / 2,
        oy = (size.height - kH * min(size.width / kW, size.height / kH)) / 2;
  Offset toLogical(Offset p) => Offset((p.dx - ox) / s, (p.dy - oy) / s);
}

class BodyView extends StatelessWidget {
  const BodyView({super.key, required this.game, required this.frame, required this.onOrgan});
  final Game game;
  final Listenable frame;
  final void Function(String organ) onOrgan;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final size = c.biggest;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _tap(_Fit(size).toLogical(d.localPosition)),
        child: CustomPaint(size: size, painter: BodyPainter(game, frame)),
      );
    });
  }

  void _tap(Offset l) {
    final b = l - const Offset(kBodyX, 0);
    for (final bub in game.bubbles.reversed) {
      if ((bub.pos - b).distance < 24) {
        game.collect(bub);
        return;
      }
    }
    for (final (k, left, y) in labels) {
      final r = left ? Rect.fromLTWH(0, y - 18, 110, 32) : Rect.fromLTWH(kW - 110, y - 18, 110, 32);
      if (r.contains(l)) return onOrgan(k);
    }
    final k = Anatomy.of(game.sil).hit(b);
    if (k != null) onOrgan(k);
  }
}

class BodyPainter extends CustomPainter {
  BodyPainter(this.g, Listenable frame) : super(repaint: frame);
  final Game g;
  Anatomy get a => Anatomy.of(g.sil);
  static final Map<String, (ui.PathMetric, Path)> _routePaths = {};
  static final Map<String, TextPainter> _text = {};

  (ui.PathMetric, Path) _route(String from, String to) {
    return _routePaths.putIfAbsent('$from>$to', () {
      final p0 = anchor[from]!, p1 = anchor[to]!;
      final d = p1 - p0;
      final n = Offset(-d.dy, d.dx) / max(1, d.distance);
      final bend = ((from.codeUnitAt(0) + to.codeUnitAt(1)) % 2 == 0 ? 1 : -1) * d.distance * .16;
      final c = Offset.lerp(p0, p1, .5)! + n * bend;
      final p = Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(c.dx, c.dy, p1.dx, p1.dy);
      return (p.computeMetrics().first, p);
    });
  }

  TextPainter _label(String text, Color c, double size, {FontWeight w = FontWeight.w500}) {
    final key = '$text|${c.toARGB32()}|$size';
    return _text.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(text: text, style: TextStyle(fontFamily: 'Rubik', fontSize: size, color: c, fontVariations: [FontVariation('wght', w.value.toDouble())])),
        textDirection: TextDirection.ltr,
      )..layout();
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final f = _Fit(size);
    final t = g.clock;
    final pc = g.ty.color;
    _background(canvas, size, t);
    canvas.save();
    canvas.translate(f.ox, f.oy);
    canvas.scale(f.s);

    canvas.save();
    canvas.translate(kBodyX, 0);
    canvas.drawPicture(a.picture(g.style));
    _organOverlays(canvas, t, infectionColor(g.style, pc));
    _bbb(canvas, t);
    _routes(canvas, t);
    _particles(canvas);
    _bubbles(canvas, t, pc);
    canvas.restore();

    _labels(canvas, infectionColor(g.style, pc));
    canvas.restore();
  }

  /// Color con el que se pinta la infección en cada estilo.
  static Color infectionColor(String style, Color pc) => switch (style) {
        'holograma' => const Color(0xFFFF3BD4),
        'rayos' => const Color(0xFFFFB347),
        'termica' => const Color(0xFFFFF59D),
        'mapa' => const Color(0xFFE63946),
        _ => pc,
      };

  void _background(Canvas c, Size s, double t) {
    final r = Offset.zero & s;
    final ctr = s.center(Offset.zero);
    switch (g.style) {
      case 'holograma':
        c.drawRect(r, Paint()..color = const Color(0xFF021018));
        final ln = Paint()..color = const Color(0xFF39D0FF).withValues(alpha: .05);
        for (var y = 0.0; y < s.height; y += 4) {
          c.drawRect(Rect.fromLTWH(0, y, s.width, 1), ln);
        }
        final ring = Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xFF39D0FF).withValues(alpha: .1);
        for (var i = 1; i <= 3; i++) {
          final rad = min(s.width, s.height) * .17 * i;
          for (var a = 0.0; a < 2 * pi; a += .08) {
            c.drawArc(Rect.fromCircle(center: ctr, radius: rad), a + t * .05 * (i.isEven ? 1 : -1), .03, false, ring);
          }
        }
        return;
      case 'rayos':
        c.drawRect(r, Paint()
          ..shader = ui.Gradient.radial(ctr, max(s.width, s.height) * .7, const [Color(0xFF14263A), Color(0xFF03070D)]));
        return;
      case 'termica':
        c.drawRect(r, Paint()
          ..shader = ui.Gradient.radial(ctr, max(s.width, s.height) * .7, const [Color(0xFF120624), Color(0xFF05020B)]));
        return;
      case 'mapa':
        c.drawRect(r, Paint()
          ..shader = ui.Gradient.radial(ctr, max(s.width, s.height) * .7, const [Color(0xFF16364D), Color(0xFF0A1A28)]));
        final iso = Paint()..style = PaintingStyle.stroke;
        for (var i = 0; i < 6; i++) {
          iso.color = const Color(0xFF5A8FB0).withValues(alpha: .16 - i * .022);
          final w = min(s.width, s.height) * (.42 + i * .16);
          c.drawOval(Rect.fromCenter(center: ctr, width: w, height: w * 1.5), iso);
        }
        return;
    }
    c.drawRect(r, Paint()
      ..shader = ui.Gradient.radial(s.center(Offset.zero), max(s.width, s.height) * .7,
          [const Color(0xFF0D2A33), AppColors.bg], const [0, 1]));
    final grid = Paint()
      ..color = const Color(0xFF6FD3E6).withValues(alpha: .045)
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
      ..color = const Color(0xFF6FD3E6).withValues(alpha: .06);
    for (var i = 1; i <= 3; i++) {
      c.drawCircle(s.center(Offset.zero), min(s.width, s.height) * .16 * i, ring);
    }
    final sy = (t * 60) % (s.height + 200) - 100;
    c.drawRect(Rect.fromLTWH(0, sy - 60, s.width, 120), Paint()
      ..shader = ui.Gradient.linear(Offset(0, sy - 60), Offset(0, sy + 60), [
        const Color(0x006FD3E6),
        const Color(0xFF6FD3E6).withValues(alpha: .05),
        const Color(0x006FD3E6),
      ], const [0, .5, 1]));
  }

  void _organOverlays(Canvas c, double t, Color pc) {
    for (final k in Anatomy.drawOrder) {
      final o = g.org[k]!;
      final vis = a.visible[k]!;
      final sel = g.sel == k;
      final can = g.phase == Phase.entry && entries.containsKey(k);
      if (o.i > .005) {
        final pulse = .55 + .45 * sin(t * 3 + k.hashCode % 7);
        c.drawPath(vis, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = pc.withValues(alpha: (min(1, o.i * 4) * .45 * pulse).toDouble())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      }
      if (o.i > 0 || o.d > 0) {
        c.save();
        c.clipPath(vis);
        if (o.i > 0 && g.style != 'mapa') {
          c.drawPath(vis, Paint()..color = pc.withValues(alpha: min(.42, o.i * .5)));
        }
        final cols = a.colonies[k]!;
        final n = cols.length;
        for (var j = 0; j < n; j++) {
          final (p, r) = cols[j];
          final th = j / n;
          final gi = ((o.i - th * .85) * 5).clamp(0.0, 1.0);
          if (gi > 0) {
            final rr = r * gi * (.85 + .15 * sin(t * 2.2 + j));
            _colony(c, p, rr, pc);
          }
          final gd = ((o.d - (1 - th) * .85) * 5).clamp(0.0, 1.0);
          if (gd > 0) {
            c.drawCircle(p + Offset(r * .3, -r * .2), r * gd * .9, Paint()..color = const Color(0xFF1A0B0D).withValues(alpha: .75));
          }
        }
        if (g.style == 'mapa' && o.i > 0) _hatch(c, k, o.i, pc);
        if (o.d > 0) {
          c.drawPath(vis, Paint()..color = const Color(0xFF120608).withValues(alpha: o.d * .6));
        }
        c.restore();
      }
      if (can) {
        final pulse = .5 + .5 * sin(t * 4);
        c.drawPath(vis, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = pc.withValues(alpha: .35 * pulse)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        c.drawPath(vis, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = pc.withValues(alpha: .6 + .4 * pulse));
      }
      if (sel) {
        c.drawPath(vis, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..color = Colors.white.withValues(alpha: .3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        c.drawPath(vis, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = Colors.white);
      }
    }
  }

  void _colony(Canvas c, Offset p, double rr, Color ic) {
    switch (g.style) {
      case 'holograma':
        c.drawCircle(p, rr * .9, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = lighten(ic, .3));
        c.drawCircle(p, rr * .32, Paint()..color = lighten(ic, .7));
      case 'rayos':
        c.drawCircle(p, rr * 1.1, Paint()
          ..color = ic.withValues(alpha: .7)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, rr * .5 + .5));
      case 'termica':
        c.drawCircle(p, rr * 1.35, Paint()
          ..color = ic.withValues(alpha: .65)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, rr * .5 + .5));
        c.drawCircle(p, rr * .55, Paint()..color = Colors.white);
      case 'mapa':
        break; // el mapa usa territorio rayado
      default:
        c.drawCircle(p, rr * 1.5, Paint()..color = ic.withValues(alpha: .22));
        c.drawCircle(p, rr, Paint()..color = ic.withValues(alpha: .55));
        c.drawCircle(p, rr * .4, Paint()..color = lighten(ic, .6).withValues(alpha: .8));
    }
  }

  /// Territorio conquistado: rayado rojo sobre las colonias crecidas.
  void _hatch(Canvas c, String k, double inf, Color ic) {
    final cols = a.colonies[k]!;
    final area = Path();
    for (var j = 0; j < cols.length; j++) {
      final gi = ((inf - j / cols.length * .85) * 5).clamp(0.0, 1.0);
      if (gi > 0) area.addOval(Rect.fromCircle(center: cols[j].$1, radius: cols[j].$2 * 1.6 * gi));
    }
    final b = a.visible[k]!.getBounds();
    c.save();
    c.clipPath(area);
    c.drawRect(b, Paint()..color = ic.withValues(alpha: .35));
    final ln = Paint()
      ..color = ic
      ..strokeWidth = 2.2;
    for (var x = b.left - b.height; x < b.right; x += 6) {
      c.drawLine(Offset(x, b.bottom), Offset(x + b.height, b.top), ln);
    }
    c.restore();
  }

  void _bbb(Canvas c, double t) {
    if (!g.sealed) return;
    final r = Rect.fromCenter(center: const Offset(200, 62), width: 104, height: 86);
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
      final a0 = i / segs * 2 * pi + t * .15;
      c.drawArc(r, a0, 2 * pi / segs * .6, false, p);
    }
  }

  void _routes(Canvas c, double t) {
    final lit = Paint()..style = PaintingStyle.fill;
    for (final (from, to, route) in edges) {
      final lv = g.x.r[route] ?? 0;
      if (lv <= 0) continue;
      final blocked = (from == 'cer' || to == 'cer') && g.brainFactor(route) == 0;
      final (m, path) = _route(from, to);
      final col = routes[route]!.color;
      c.drawPath(path, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = col.withValues(alpha: blocked ? .08 : .22));
      if (blocked) continue;
      final len = m.length;
      final phase = (t * 26) % 16;
      lit.color = col.withValues(alpha: .75);
      for (var s = phase; s < len; s += 16) {
        final tg = m.getTangentForOffset(s);
        if (tg != null) c.drawCircle(tg.position, 1.5, lit);
      }
    }
  }

  void _particles(Canvas c) {
    for (final p in g.particles) {
      final u = ((g.clock - p.born) / .9).clamp(0.0, 1.0);
      final (m, _) = _route(p.from, p.to);
      final tg = m.getTangentForOffset(m.length * Curves.easeInOut.transform(u));
      if (tg == null) continue;
      c.drawCircle(tg.position, 9, Paint()
        ..color = p.color.withValues(alpha: .35 * (1 - u * .5))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      c.drawCircle(tg.position, 3.4, Paint()..color = lighten(p.color, .5));
    }
  }

  void _bubbles(Canvas c, double t, Color pc) {
    for (final b in g.bubbles) {
      final age = t - b.born;
      final s = Curves.elasticOut.transform((age * 2.2).clamp(0.0, 1.0));
      final fade = age > 6 ? (7 - age).clamp(0.0, 1.0) : 1.0;
      final pos = b.pos + Offset(0, sin(t * 2 + b.pos.dx) * 2.5);
      final r = 17.0 * s;
      if (r <= 0) continue;
      c.drawCircle(pos, r + 7, Paint()
        ..color = pc.withValues(alpha: .35 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
      c.drawCircle(pos, r, Paint()
        ..shader = ui.Gradient.radial(pos - Offset(r * .35, r * .4), r * 1.3,
            [lighten(pc, .7).withValues(alpha: fade), pc.withValues(alpha: fade), darken(pc, .45).withValues(alpha: fade)], const [0, .45, 1]));
      c.drawCircle(pos, r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: .8 * fade));
      c.drawOval(Rect.fromCenter(center: pos - Offset(r * .3, r * .45), width: r * .8, height: r * .4),
          Paint()..color = Colors.white.withValues(alpha: .55 * fade));
      if (s > .6) {
        final tp = _label('+${b.value}', const Color(0xFF07161B), 14, w: FontWeight.w700);
        tp.paint(c, pos - Offset(tp.width / 2, tp.height / 2 - 1));
      }
    }
  }

  void _labels(Canvas c, Color pc) {
    for (final (k, left, y) in labels) {
      final o = g.org[k]!;
      final col = o.d > .6 ? const Color(0xFFFF8796) : o.i > .01 ? pc : AppColors.mut;
      final tp = _label(organs[k]!.name, col, 16);
      final x = left ? 8.0 : kW - 8 - tp.width;
      tp.paint(c, Offset(x, y - tp.height + 2));
      final bx = left ? 8.0 : kW - 96;
      final a0 = anchor[k]! + const Offset(kBodyX, 0);
      final start = Offset(left ? bx + 90 : bx - 2, y + 7);
      c.drawLine(start, a0, Paint()
        ..color = (g.sel == k ? Colors.white : const Color(0xFF9FD6E0)).withValues(alpha: g.sel == k ? .7 : .22)
        ..strokeWidth = 1);
      c.drawCircle(a0, 2.4, Paint()..color = const Color(0xFF9FD6E0).withValues(alpha: .6));
      final bar = RRect.fromRectAndRadius(Rect.fromLTWH(bx, y + 5, 88, 4), const Radius.circular(2));
      c.drawRRect(bar, Paint()..color = const Color(0xFF17343C));
      c.save();
      c.clipRRect(bar);
      c.drawRect(Rect.fromLTWH(bx, y + 5, 88 * o.d, 4), Paint()..color = const Color(0xFF8A2D3C));
      c.drawRect(Rect.fromLTWH(bx + 88 * o.d, y + 5, 88 * o.i, 4), Paint()..color = pc);
      c.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BodyPainter old) => old.g != g;
}
