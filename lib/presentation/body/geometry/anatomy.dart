import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show Offset, Path, Rect, Color, PathOperation;

import '../../theme/color_utils.dart';
import '../../theme/palette.dart';
import 'body_spec.dart';
import 'path_utils.dart';

export 'body_spec.dart';

/// Pieza de un órgano con su color de tejido de referencia.
class Part {
  final Path path;
  final Color color;
  const Part(this.path, this.color);
}

/// Trazo de detalle (pliegues, nervios, fibras...) de un órgano.
class Detail {
  final Path path;
  final Color color;
  final double width;
  const Detail(this.path, this.color, this.width);
}

/// Geometría del cuerpo para una silueta: piezas, formas visibles, colonias y
/// detección de toques. No dibuja nada: de eso se encargan los estilos.
class Anatomy {
  Anatomy._(this.spec) {
    _build();
  }
  final BodySpec spec;
  static final Map<String, Anatomy> _cache = {};
  static Anatomy of(String sil) => _cache.putIfAbsent(sil, () => Anatomy._(bodySpecs[sil] ?? bodySpecs['neutra']!));

  /// Orden de dibujo (de atrás hacia delante).
  static const drawOrder = ['pie', 'hue', 'med', 'mus', 'rin', 'int', 'vej', 'pan', 'est', 'hig', 'baz', 'pul', 'cor', 'gar', 'cer'];

  late final Path silhouette;
  final Map<String, List<Part>> parts = {};
  final Map<String, Path> shape = {}; // unión de las piezas
  final Map<String, Path> visible = {}; // forma menos lo que tiene delante
  final Map<String, List<(Offset, double)>> colonies = {};
  final Map<String, List<Detail>> details = {};
  /// Huesos extra que solo se dibujan en estilos de radiografía.
  final List<Path> xray = [];

  void _add(String k, Path p, Color c) => (parts[k] ??= []).add(Part(p, c));
  void _addSym(String k, Path p, Color c) {
    _add(k, p, c);
    _add(k, mirror(p), c);
  }

  void _detail(String k, Path p, Color c, double w, {double alpha = 1}) =>
      (details[k] ??= []).add(Detail(p, c.withValues(alpha: alpha), w));

  void _build() {
    // ---- Silueta (piel): contorno anatómico continuo
    final b = spec;
    silhouette = b.outline();
    _add('pie', silhouette, Palette.organ('pie'));
    final (sh, el, wr) = (b.sh, b.el, b.wr);
    final (hp, kn, an) = (b.hip, b.knee, b.ankle);
    Offset nrm(Offset a, Offset c) {
      final d = (c - a) / (c - a).distance;
      return Offset(-d.dy, d.dx);
    }
    Offset dir(Offset a, Offset c) => (c - a) / (c - a).distance;
    final n1 = nrm(sh, el), n2 = nrm(el, wr), nl = nrm(hp, kn), d2 = dir(el, wr), dl = dir(kn, an);
    Offset lp(Offset a, Offset c, double t) => Offset.lerp(a, c, t)!;

    // ---- Huesos: costillas, clavículas, pelvis, tibias, rótulas
    const bone = Color(0xFFD9CCB2);
    for (var i = 0; i < 7; i++) {
      final y = 206.0 + i * 19;
      _addSym('hue', tube([Offset(196, y), Offset(160 - i * 2.0, y - 6), Offset(128 + i * 1.5, y + 14), Offset(122 + i * 3.0, y + 34)], const [4.5, 4, 3]), bone);
    }
    _addSym('hue', tube([const Offset(194, 182), const Offset(166, 188), const Offset(140, 186), Offset(sh.dx + 4, sh.dy - 6)], const [8, 7, 7]), bone);
    _addSym('hue', svg('M196 522 C186 506 166 490 146 488 C132 488 126 504 130 520 C134 538 150 554 170 560 C182 562 190 554 194 546 Z'), bone);
    _addSym('hue', tube([kn + dl * 8, lp(kn, an, .5), an - dl * 4], const [11, 9, 10]), bone);
    _addSym('hue', Path()..addOval(Rect.fromCenter(center: kn - const Offset(0, 6), width: 18, height: 20)), bone);
    // huesos que solo se ven en la radiografía
    for (final p in [
      Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCenter(center: const Offset(200, 64), width: b.headW * 1.86, height: 108)),
          Path()..addOval(Rect.fromCenter(center: const Offset(200, 64), width: b.headW * 1.86 - 9, height: 99))),
      tube([sh + dir(sh, el) * 6, el], const [9, 7]),
      tube([el, wr], const [6, 7]),
      tube([el + n2 * 4, wr + n2 * 4], const [4, 5]),
      tube([hp + const Offset(-6, -4), kn - const Offset(0, 10)], const [13, 11]),
      tube([kn + dl * 8 - nl * 9, an - nl * 7], const [4, 4]),
    ]) {
      xray.add(p);
      xray.add(mirror(p));
    }

    // ---- Médula espinal: vértebras + tronco encefálico; nervios como detalle
    const ver = Color(0xFFF0D46A);
    _add('med', tube(const [Offset(200, 92), Offset(200, 124)], const [12, 9]), ver);
    for (var y = 126.0; y < 548; y += 13) {
      _add('med', Path()..addRRect(ui.RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(200, y), width: 15, height: 10), const ui.Radius.circular(3))), ver);
    }
    final nerves = [
      [const Offset(200, 192), const Offset(150, 198), sh + const Offset(2, 16), lp(sh, el, .5), el, wr + d2 * 20],
      [const Offset(200, 548), const Offset(176, 570), lp(hp, kn, .5) + const Offset(6, 0), kn, an],
      [const Offset(200, 300), const Offset(160, 312), const Offset(118, 330)],
      [const Offset(200, 420), const Offset(160, 432), const Offset(118, 448)],
    ];
    for (final n in nerves) {
      _detail('med', smoothStroke(n), ver, 1.6, alpha: .75);
      _detail('med', smoothStroke(n.map(mo).toList()), ver, 1.6, alpha: .75);
    }
    _detail('med', smoothStroke(const [Offset(200, 96), Offset(200, 548)]), const Color(0xFFFFF3B0), 2.2, alpha: .9);

    // ---- Músculos (siguen las articulaciones de cada silueta)
    const mus = Color(0xFFB8425A);
    final muscles = [
      (sh - dir(sh, el) * 4 + n1 * 5, lp(sh, el, .34) + n1 * 5, b.wUp * .78),
      (lp(sh, el, .3) - n1 * 2, lp(sh, el, .92), b.wUp * .6),
      (el + d2 * 6 + n2 * 2, lp(el, wr, .72), b.wFore * .62),
      (lp(hp, kn, .06) + nl * 6, lp(hp, kn, .9), b.wTh * .5),
      (kn + dl * 10 + nl * 4, lp(kn, an, .78), b.wCalf * .42),
    ];
    for (final (a, c, w) in muscles) {
      final p = leaf(a, c, w);
      _addSym('mus', p, mus);
      final d = c - a, n = Offset(-d.dy, d.dx) / d.distance;
      for (final s in [-.22, 0.0, .22]) {
        final f = smoothStroke([a + d * .1 + n * w * s * .5, lp(a, c, .5) + n * w * s, c - d * .1 + n * w * s * .5]);
        _detail('mus', f, lighten(mus, .25), .8, alpha: .55);
        _detail('mus', mirror(f), lighten(mus, .25), .8, alpha: .55);
      }
    }
    // relieves de la piel
    for (final p in [...b.skinLines(), ...b.fingerLines()]) {
      _detail('pie', p, const Color(0xFFFFE1D3), 1.1, alpha: .28);
      _detail('pie', mirror(p), const Color(0xFFFFE1D3), 1.1, alpha: .28);
    }
    _detail('pie', Path()..addOval(Rect.fromCircle(center: const Offset(200, 432), radius: 2.6)), const Color(0xFFFFE1D3), 1.1, alpha: .35);

    // ---- Riñones y uréteres
    const kid = Color(0xFF9B2F46);
    final kidney = svg('M148 408 C134 408 128 422 128 434 C128 448 136 458 148 458 C158 458 162 450 158 444 C154 438 154 428 158 422 C162 414 158 408 148 408 Z');
    _addSym('rin', kidney, kid);
    _addSym('rin', tube(const [Offset(158, 440), Offset(168, 480), Offset(182, 530), Offset(192, 548)], const [3.5, 3]), const Color(0xFFD9B76A));
    _addSym('rin', rotOval(const Offset(150, 404), 18, 9, -15), const Color(0xFFD99A5C));

    // ---- Intestinos
    const gut = Color(0xFFD69384);
    _add('int', Path()..addRRect(ui.RRect.fromRectAndRadius(const Rect.fromLTWH(166, 452, 68, 74), const ui.Radius.circular(18))), const Color(0xFFC77D73));
    final colonPts = const [Offset(170, 532), Offset(160, 504), Offset(160, 458), Offset(174, 444), Offset(226, 444), Offset(240, 458), Offset(240, 506), Offset(230, 532), Offset(212, 540)];
    _add('int', tube(colonPts, const [15, 15, 15, 14, 14, 15, 14, 12]), const Color(0xFFD9A08D));
    final small = smoothStroke(const [Offset(180, 462), Offset(220, 462), Offset(222, 474), Offset(180, 476), Offset(178, 488), Offset(220, 488), Offset(222, 500), Offset(180, 502), Offset(180, 514), Offset(218, 514)]);
    _detail('int', small, darken(gut, .3), 10.5);
    _detail('int', small, gut, 8);
    _detail('int', small, lighten(gut, .35), 2, alpha: .6);
    final cs = spline(colonPts);
    for (var i = 2; i < cs.length - 1; i += 4) {
      final d = cs[i + 1] - cs[i - 1], n = Offset(-d.dy, d.dx) / d.distance;
      _detail('int', Path()..moveTo((cs[i] + n * 7).dx, (cs[i] + n * 7).dy)..lineTo((cs[i] - n * 7).dx, (cs[i] - n * 7).dy), darken(gut, .35), 1.2, alpha: .7);
    }

    // ---- Vejiga
    _add('vej', svg('M200 538 C216 538 224 548 222 558 C220 568 210 572 200 572 C190 572 180 568 178 558 C176 548 184 538 200 538 Z'), const Color(0xFFD4AE57));

    // ---- Páncreas
    const pan = Color(0xFFE2B86A);
    _add('pan', svg('M196 412 C210 402 240 408 262 400 C272 397 276 408 266 413 C244 422 214 424 198 422 C190 421 188 415 196 412 Z'), pan);
    final rnd = Random(7);
    for (var i = 0; i < 18; i++) {
      final x = 198 + rnd.nextDouble() * 66, y = 408 + rnd.nextDouble() * 12 - (x - 200) * .08;
      _detail('pan', Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: 1.6)), darken(pan, .3), .8, alpha: .6);
    }

    // ---- Estómago y esófago
    const sto = Color(0xFFDB9C7C);
    _add('est', tube(const [Offset(204, 196), Offset(206, 260), Offset(214, 320), Offset(232, 356)], const [7, 7, 8]), darken(sto, .1));
    _add('est', svg('M232 356 C252 343 282 350 284 376 C286 404 266 422 240 424 C220 425 206 416 202 405 C216 404 230 398 236 388 C240 378 236 368 232 356 Z'), sto);
    for (var i = 0; i < 4; i++) {
      _detail('est', smoothStroke([Offset(246 + i * 7.0, 360 + i * 2.0), Offset(250 + i * 6.0, 384), Offset(240 + i * 5.0, 412 - i * 2.0)]), darken(sto, .25), 1, alpha: .6);
    }

    // ---- Hígado y vesícula
    const liv = Color(0xFF8E3A2C);
    _add('hig', svg('M124 350 C140 334 196 332 238 346 C246 349 246 356 240 360 C226 372 206 386 176 396 C156 402 136 398 128 384 C120 372 120 360 124 350 Z'), liv);
    _add('hig', rotOval(const Offset(198, 386), 11, 18, -20), const Color(0xFF5F8F3A));
    _detail('hig', smoothStroke(const [Offset(198, 340), Offset(192, 360), Offset(184, 380), Offset(178, 394)]), lighten(liv, .25), 1.2, alpha: .6);

    // ---- Bazo
    _add('baz', rotOval(const Offset(290, 362), 22, 44, -18), const Color(0xFF7A2A4B));

    // ---- Pulmones
    const lun = Color(0xFFE0859C);
    _add('pul', svg('M178 196 C156 200 136 228 131 272 C127 316 136 346 158 350 C176 352 190 340 192 318 L192 230 C192 210 188 198 178 196 Z'), lun);
    _add('pul', svg('M222 196 C244 200 264 228 269 272 C273 316 264 346 242 350 C230 351 224 344 221 334 C228 326 232 316 230 306 C226 296 214 292 208 286 L208 230 C208 210 212 198 222 196 Z'), lun);
    _detail('pul', smoothStroke(const [Offset(136, 306), Offset(156, 288), Offset(176, 262), Offset(190, 238)]), darken(lun, .35), 1.2, alpha: .7);
    _detail('pul', smoothStroke(const [Offset(134, 264), Offset(154, 268), Offset(176, 266)]), darken(lun, .35), 1.2, alpha: .7);
    _detail('pul', smoothStroke(const [Offset(264, 306), Offset(244, 288), Offset(224, 262), Offset(210, 238)]), darken(lun, .35), 1.2, alpha: .7);
    final tree = Path();
    void branch(Offset o, double ang, double len, int depth) {
      final e = o + Offset(cos(ang), sin(ang)) * len;
      tree
        ..moveTo(o.dx, o.dy)
        ..lineTo(e.dx, e.dy);
      if (depth > 0) {
        branch(e, ang - .45, len * .72, depth - 1);
        branch(e, ang + .4, len * .72, depth - 1);
      }
    }
    branch(const Offset(180, 228), 1.9, 22, 4);
    branch(const Offset(220, 228), 1.24, 22, 4);
    _detail('pul', tree, lighten(lun, .4), .9, alpha: .55);

    // ---- Corazón y grandes vasos
    const hea = Color(0xFFC4283F);
    _add('cor', tube(const [Offset(194, 248), Offset(196, 270), Offset(200, 292)], const [9, 9]), const Color(0xFF5C4C94));
    _add('cor', tube(const [Offset(212, 290), Offset(206, 266), Offset(211, 250), Offset(225, 248), Offset(233, 264)], const [11, 11, 10]), const Color(0xFFD8364C));
    _add('cor', tube(const [Offset(224, 292), Offset(228, 276), Offset(240, 270)], const [9, 8]), const Color(0xFF6F5BB0));
    final heart = svg('M214 282 C204 266 182 272 186 294 C189 312 208 324 222 338 C236 322 252 308 248 290 C245 272 224 268 214 282 Z');
    final hm = Float64List.fromList([cos(.24), sin(.24), 0, 0, -sin(.24), cos(.24), 0, 0, 0, 0, 1, 0, 217 - cos(.24) * 217 + sin(.24) * 300, 300 - sin(.24) * 217 - cos(.24) * 300, 0, 1]);
    _add('cor', heart.transform(hm), hea);
    _detail('cor', smoothStroke(const [Offset(214, 286), Offset(210, 302), Offset(216, 320), Offset(222, 330)]), const Color(0xFFFFC36B), 1.2, alpha: .75);
    _detail('cor', smoothStroke(const [Offset(226, 288), Offset(238, 298), Offset(240, 312)]), const Color(0xFFFFC36B), 1, alpha: .6);

    // ---- Garganta: faringe, laringe, tráquea, bronquios
    const thr = Color(0xFFDE7F86);
    _add('gar', tube(const [Offset(200, 106), Offset(200, 130), Offset(200, 150)], const [16, 18, 15]), thr);
    _add('gar', Path()..addRRect(ui.RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(200, 152), width: 22, height: 22), const ui.Radius.circular(6))), lighten(thr, .1));
    _add('gar', tube(const [Offset(200, 160), Offset(200, 204)], const [13, 13]), lighten(thr, .2));
    _addSym('gar', tube(const [Offset(200, 202), Offset(188, 212), Offset(180, 226)], const [10, 8, 6]), lighten(thr, .2));
    for (var y = 166.0; y < 202; y += 6) {
      _detail('gar', Path()..moveTo(194, y)..lineTo(206, y), darken(thr, .3), 1.4, alpha: .7);
    }

    // ---- Cerebro
    const bra = Color(0xFFE89AAB);
    _add('cer', svg('M200 30 C176 28 160 40 159 58 C158 76 168 92 186 95 L200 96 L214 95 C232 92 242 76 241 58 C240 40 224 28 200 30 Z'), bra);
    final gy = Random(3);
    for (final side in [-1.0, 1.0]) {
      for (var row = 0; row < 5; row++) {
        final y = 40.0 + row * 11;
        final pts = <Offset>[];
        for (var j = 0; j < 5; j++) {
          pts.add(Offset(200 + side * (5 + j * 7.5), y + (j.isEven ? -3 : 3) + gy.nextDouble() * 3));
        }
        _detail('cer', smoothStroke(pts), darken(bra, .32), 1.3, alpha: .75);
      }
    }
    _detail('cer', smoothStroke(const [Offset(200, 31), Offset(200, 95)]), darken(bra, .45), 1.8);

    // ---- Formas, visibles y colonias
    for (final k in drawOrder) {
      shape[k] = unionAll(parts[k]!.map((p) => p.path));
    }
    for (var i = 0; i < drawOrder.length; i++) {
      final front = unionAll(drawOrder.sublist(i + 1).map((k) => shape[k]!));
      visible[drawOrder[i]] = Path.combine(PathOperation.difference, shape[drawOrder[i]]!, front);
    }
    final cr = Random(11);
    for (final k in drawOrder) {
      final v = visible[k]!, b = v.getBounds();
      final area = b.width * b.height;
      final n = (area / 260).clamp(6, 46).round();
      final r = sqrt(area / n) * .55;
      final out = <(Offset, double)>[];
      var tries = 0;
      while (out.length < n && tries < 4000) {
        tries++;
        final p = Offset(b.left + cr.nextDouble() * b.width, b.top + cr.nextDouble() * b.height);
        if (v.contains(p)) out.add((p, r * (.7 + cr.nextDouble() * .6)));
      }
      colonies[k] = out;
    }
  }

  /// Órgano bajo un punto (coordenadas del cuerpo).
  String? hit(Offset p) {
    for (final k in drawOrder.reversed) {
      if (visible[k]!.contains(p)) return k;
    }
    if ((p.dx - 200).abs() < 9 && p.dy > 120 && p.dy < 548) return 'med';
    return null;
  }
}
