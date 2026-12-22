import 'dart:ui' show Offset, Path;

import 'path_utils.dart' show spline, smoothStroke, mo;

/// Proporciones de una silueta. Se describe la mitad izquierda (x < 200);
/// la derecha es su reflejo. Los órganos del tronco no se mueven entre siluetas.
class BodySpec {
  const BodySpec({
    required this.headW,
    required this.headTop,
    required this.headH,
    required this.neckX,
    required this.neckBaseY,
    required this.sh,
    required this.el,
    required this.wr,
    required this.wUp,
    required this.wEl,
    required this.wFore,
    required this.wWr,
    required this.torso,
    required this.crotchY,
    required this.hip,
    required this.knee,
    required this.ankle,
    required this.wTh,
    required this.wK,
    required this.wCalf,
    required this.wAnk,
    this.chest = 0,
    this.handScale = 1,
  });

  final double headW, headTop, headH, neckX, neckBaseY;
  final Offset sh, el, wr; // hombro, codo, muñeca
  final double wUp, wEl, wFore, wWr;
  final List<Offset> torso; // costado, de la axila a la cadera
  final double crotchY;
  final Offset hip, knee, ankle;
  final double wTh, wK, wCalf, wAnk;
  final int chest; // 0 neutro, 1 pectoral, 2 pecho
  final double handScale;

  static Offset _n(Offset a, Offset b) {
    final d = (b - a) / (b - a).distance;
    return Offset(-d.dy, d.dx);
  }

  static Offset _d(Offset a, Offset b) => (b - a) / (b - a).distance;
  static Offset _l(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;

  /// Puntos de la mitad izquierda, de la coronilla a la entrepierna.
  List<Offset> half() {
    final hw = headW, t = headTop, hh = headH;
    final n1 = _n(sh, el), d1 = _d(sh, el), n2 = _n(el, wr);
    final nl = _n(hip, knee), nc = _n(knee, ankle);
    final jawY = t + hh * .8;
    return [
      Offset(200, t),
      Offset(200 - hw * .58, t + hh * .04),
      Offset(200 - hw * .92, t + hh * .2),
      Offset(200 - hw, t + hh * .42),
      Offset(200 - hw * .96, t + hh * .6),
      Offset(200 - hw * .8, jawY - 4),
      Offset(200 - hw * .58, jawY + hh * .1),
      Offset(neckX, jawY + hh * .12),
      Offset(neckX - 1, neckBaseY - 12),
      Offset(neckX - 12, neckBaseY + 2),
      Offset(sh.dx + 22, sh.dy - 14),
      sh + n1 * (wUp / 2 + 6) - d1 * 6, // deltoides
      _l(sh, el, .45) + n1 * (wUp * .47),
      el + (n1 + n2) / 2 * (wEl / 2),
      _l(el, wr, .28) + n2 * (wFore / 2),
      ...hand(),
      _l(el, wr, .3) - n2 * (wFore / 2 * .86),
      el - (n1 + n2) / 2 * (wEl / 2),
      _l(sh, el, .5) - n1 * (wUp * .44),
      sh + d1 * 40 - n1 * (wUp * .44), // axila
      ...torso,
      _l(hip, knee, .25) + nl * (wTh / 2),
      _l(hip, knee, .62) + nl * (wTh * .44),
      knee + nl * (wK / 2),
      _l(knee, ankle, .3) + nc * (wCalf / 2),
      _l(knee, ankle, .75) + nc * (wAnk / 2 + 3),
      ankle + nc * (wAnk / 2),
      ankle + Offset(-wAnk / 2 - 3, 14), // pie
      ankle + Offset(-wAnk / 2 - 1, 27),
      ankle + Offset(2, 32),
      ankle + Offset(wAnk / 2 + 3, 28),
      ankle + Offset(wAnk / 2 + 2, 14),
      ankle - nc * (wAnk / 2) + const Offset(0, 2),
      _l(knee, ankle, .72) - nc * (wAnk / 2 + 3),
      _l(knee, ankle, .3) - nc * (wCalf / 2 * .82),
      knee - nl * (wK / 2),
      _l(hip, knee, .5) - nl * (wTh * .38),
      Offset(200, crotchY),
    ];
  }

  /// Mano en posición anatómica: palma al frente y pulgar hacia fuera.
  /// Va de la muñeca exterior a la interior.
  List<Offset> hand() {
    final n2 = _n(el, wr), d2 = _d(el, wr);
    final h = wWr / 2, k = handScale;
    Offset q(double along, double side) => wr + d2 * (along * k) + n2 * side;
    return [
      q(0, h),
      q(8, h + 3),
      q(18, h + 6 * k), // eminencia del pulgar
      q(30, h + 7 * k),
      q(37, h + 4.5 * k), // punta del pulgar
      q(33, h + 1.5),
      q(44, h + 3),
      q(56, h + 1),
      q(63, 5),
      q(66, -1), // yemas
      q(63, -7),
      q(52, -h - 3),
      q(30, -h - 3.5),
      q(10, -h - 1),
      q(0, -h),
    ];
  }

  /// Separación de los dedos (mitad izquierda).
  List<Path> fingerLines() {
    final n2 = _n(el, wr), d2 = _d(el, wr), k = handScale;
    return [
      for (final side in [-6.0, -1.0, 4.0])
        smoothStroke([wr + d2 * (47 * k) + n2 * side, wr + d2 * (60 * k) + n2 * side * 1.05]),
    ];
  }

  /// Contorno cerrado y suave del cuerpo entero.
  Path outline() {
    final l = half();
    final r = l.sublist(1, l.length - 1).reversed.map(mo).toList();
    final loop = [...l, ...r];
    final n = loop.length;
    final ext = [loop[n - 1], ...loop, loop[0], loop[1]];
    final pts = spline(ext, seg: 8);
    // quitar el primer y el último tramo (solo servían de apoyo)
    final core = pts.sublist(8, pts.length - 8);
    return Path()..addPolygon(core, true);
  }

  /// Relieves sutiles (mitad izquierda): clavícula, pecho, abdomen, rodilla.
  List<Path> skinLines() {
    return [
      smoothStroke([Offset(neckX - 4, neckBaseY - 22), Offset(neckX - 2, neckBaseY - 6), Offset(neckX + 8, neckBaseY + 8)]),
      if (chest == 1) smoothStroke([const Offset(196, 222), const Offset(168, 254), const Offset(140, 252), Offset(sh.dx + 14, sh.dy + 34)]),
      if (chest == 2) smoothStroke([const Offset(190, 246), const Offset(176, 272), const Offset(150, 274), const Offset(132, 256)]),
      smoothStroke([Offset(torso[2].dx + 8, torso[2].dy - 20), Offset(torso[2].dx + 22, torso[2].dy + 30), const Offset(176, 500), const Offset(194, 560)]),
      smoothStroke([knee + const Offset(-6, -8), knee + const Offset(0, 4), knee + const Offset(8, -6)]),
    ];
  }
}

const Map<String, BodySpec> bodySpecs = {
  'neutra': BodySpec(
    headW: 48, headTop: 14, headH: 118, neckX: 179, neckBaseY: 170,
    sh: Offset(106, 198), el: Offset(78, 350), wr: Offset(60, 512), wUp: 34, wEl: 26, wFore: 30, wWr: 20,
    torso: [Offset(115, 262), Offset(116, 312), Offset(118, 362), Offset(119, 396), Offset(115, 452), Offset(112, 506), Offset(115, 548)],
    crotchY: 590, hip: Offset(158, 566), knee: Offset(162, 656), ankle: Offset(158, 736),
    wTh: 80, wK: 38, wCalf: 42, wAnk: 20,
  ),
  'hombre': BodySpec(
    headW: 47, headTop: 14, headH: 120, neckX: 176, neckBaseY: 168, chest: 1,
    sh: Offset(100, 196), el: Offset(70, 350), wr: Offset(54, 512), wUp: 42, wEl: 30, wFore: 35, wWr: 23,
    torso: [Offset(110, 258), Offset(112, 312), Offset(116, 364), Offset(118, 400), Offset(115, 456), Offset(112, 508), Offset(113, 548)],
    crotchY: 590, hip: Offset(158, 566), knee: Offset(162, 656), ankle: Offset(158, 736),
    wTh: 88, wK: 42, wCalf: 48, wAnk: 22, handScale: 1.06,
  ),
  'mujer': BodySpec(
    headW: 46, headTop: 16, headH: 114, neckX: 182, neckBaseY: 172, chest: 2,
    sh: Offset(110, 202), el: Offset(84, 350), wr: Offset(68, 510), wUp: 29, wEl: 22, wFore: 26, wWr: 17,
    torso: [Offset(117, 262), Offset(116, 300), Offset(119, 350), Offset(121, 396), Offset(110, 452), Offset(101, 510), Offset(103, 548)],
    crotchY: 592, hip: Offset(151, 568), knee: Offset(163, 656), ankle: Offset(160, 736),
    wTh: 94, wK: 38, wCalf: 40, wAnk: 18, handScale: .93,
  ),
  'nino': BodySpec(
    headW: 58, headTop: 0, headH: 138, neckX: 182, neckBaseY: 172,
    sh: Offset(110, 200), el: Offset(88, 336), wr: Offset(78, 466), wUp: 30, wEl: 25, wFore: 27, wWr: 19,
    torso: [Offset(116, 264), Offset(117, 314), Offset(118, 364), Offset(117, 400), Offset(113, 452), Offset(112, 506), Offset(114, 546)],
    crotchY: 586, hip: Offset(158, 564), knee: Offset(164, 630), ankle: Offset(161, 694),
    wTh: 80, wK: 40, wCalf: 40, wAnk: 21, handScale: .85,
  ),
};
