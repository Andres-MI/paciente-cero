import 'dart:math';
import 'dart:ui' show Offset, Path, PathMetric, Rect, Size;

import '../../../domain/models.dart';

/// Disposición del mapa: tamaño del lienzo lógico, dónde va el cuerpo,
/// puntos de referencia de los órganos y etiquetas laterales.
abstract final class BodyLayout {
  /// Lienzo lógico completo (cuerpo + etiquetas).
  static const double width = 520, height = 790;

  /// Desplazamiento horizontal del cuerpo (400 x 780) dentro del lienzo.
  static const double bodyX = 60;

  /// Punto de referencia de cada órgano (coordenadas del cuerpo).
  static const Map<String, Offset> anchors = {
    'cer': Offset(200, 62), 'gar': Offset(200, 150), 'pul': Offset(158, 270), 'cor': Offset(214, 300),
    'hig': Offset(168, 366), 'est': Offset(252, 382), 'baz': Offset(290, 360), 'pan': Offset(232, 414),
    'rin': Offset(150, 432), 'int': Offset(200, 486), 'vej': Offset(200, 553), 'med': Offset(200, 240),
    'pie': Offset(272, 520), 'mus': Offset(86, 300), 'hue': Offset(160, 690),
  };

  /// Etiquetas laterales: órgano, lado (true = izquierda) y altura en el lienzo.
  static const List<(String, bool, double)> labels = [
    ('cer', true, 58), ('gar', true, 140), ('pul', true, 250), ('hig', true, 350), ('rin', true, 430),
    ('mus', true, 470), ('hue', true, 680), ('med', false, 200), ('cor', false, 290), ('baz', false, 340),
    ('est', false, 385), ('pan', false, 430), ('int', false, 482), ('vej', false, 548), ('pie', false, 612),
  ];

  static const double labelWidth = 110, barWidth = 88;

  /// Zona táctil de una etiqueta (coordenadas del lienzo).
  static Rect labelHitBox(bool left, double y) =>
      left ? Rect.fromLTWH(0, y - 18, labelWidth, 32) : Rect.fromLTWH(width - labelWidth, y - 18, labelWidth, 32);

  /// Posición de una burbuja de ADN (coordenadas del cuerpo).
  static Offset bubblePosition(Bubble b) => anchors[b.organ]! + Offset(b.jx * 14, b.jy * 14);

  static const double bubbleRadius = 17, bubbleHitRadius = 24;

  static final Map<String, (PathMetric, Path)> _routeCache = {};

  /// Curva de contagio entre dos órganos (coordenadas del cuerpo).
  static (PathMetric, Path) routeCurve(String from, String to) {
    return _routeCache.putIfAbsent('$from>$to', () {
      final p0 = anchors[from]!, p1 = anchors[to]!;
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
}

/// Ajuste del lienzo lógico al tamaño real, centrado y sin deformar.
class BodyFit {
  BodyFit(Size size)
      : scale = min(size.width / BodyLayout.width, size.height / BodyLayout.height),
        dx = (size.width - BodyLayout.width * min(size.width / BodyLayout.width, size.height / BodyLayout.height)) / 2,
        dy = (size.height - BodyLayout.height * min(size.width / BodyLayout.width, size.height / BodyLayout.height)) / 2;

  final double scale, dx, dy;

  /// Punto de pantalla → lienzo lógico.
  Offset toCanvas(Offset p) => Offset((p.dx - dx) / scale, (p.dy - dy) / scale);

  /// Lienzo lógico → coordenadas del cuerpo.
  static Offset canvasToBody(Offset p) => p - const Offset(BodyLayout.bodyX, 0);
}
