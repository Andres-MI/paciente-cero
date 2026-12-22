import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show Offset, Path, Rect, PathOperation;


/// Utilidades para construir trazados (coordenadas del cuerpo: 400 x 780).

final Float64List _mirror = Float64List.fromList([-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 400, 0, 0, 1]);
Path mirror(Path p) => p.transform(_mirror);
Offset mo(Offset o) => Offset(400 - o.dx, o.dy);

Offset _cr(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
  final t2 = t * t, t3 = t2 * t;
  return (p1 * 2 + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 + (p1 * 3 - p0 - p2 * 3 + p3) * t3) * .5;
}

/// Puntos de una curva Catmull-Rom suave que pasa por [pts].
List<Offset> spline(List<Offset> pts, {int seg = 12}) {
  if (pts.length < 3) {
    return [for (var i = 0; i <= seg; i++) Offset.lerp(pts.first, pts.last, i / seg)!];
  }
  final out = <Offset>[];
  for (var i = 0; i < pts.length - 1; i++) {
    final p0 = pts[max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[min(pts.length - 1, i + 2)];
    for (var s = 0; s < seg; s++) {
      out.add(_cr(p0, p1, p2, p3, s / seg));
    }
  }
  out.add(pts.last);
  return out;
}

/// Tubo de grosor variable a lo largo de una curva, con extremos redondeados.
Path tube(List<Offset> pts, List<double> widths, {bool caps = true}) {
  final c = spline(pts);
  final n = c.length;
  final l = <Offset>[], r = <Offset>[];
  for (var i = 0; i < n; i++) {
    final a = c[max(0, i - 1)], b = c[min(n - 1, i + 1)];
    var d = b - a;
    final len = d.distance == 0 ? 1.0 : d.distance;
    d = d / len;
    final nrm = Offset(-d.dy, d.dx);
    final u = i / (n - 1) * (widths.length - 1);
    final k = u.floor().clamp(0, widths.length - 2);
    final w = widths.length == 1 ? widths[0] : widths[k] + (widths[k + 1] - widths[k]) * (u - k);
    l.add(c[i] + nrm * (w / 2));
    r.add(c[i] - nrm * (w / 2));
  }
  var p = Path()..addPolygon([...l, ...r.reversed], true);
  if (caps) {
    p = Path.combine(PathOperation.union, p,
        Path()..addOval(Rect.fromCircle(center: c.first, radius: widths.first / 2)));
    p = Path.combine(PathOperation.union, p,
        Path()..addOval(Rect.fromCircle(center: c.last, radius: widths.last / 2)));
  }
  return p;
}

Path smoothStroke(List<Offset> pts) {
  final c = spline(pts);
  final p = Path()..moveTo(c.first.dx, c.first.dy);
  for (final o in c.skip(1)) {
    p.lineTo(o.dx, o.dy);
  }
  return p;
}

Path rotOval(Offset c, double w, double h, double deg) {
  final p = Path()..addOval(Rect.fromCenter(center: c, width: w, height: h));
  final a = deg * pi / 180, co = cos(a), si = sin(a);
  final m = Float64List.fromList(
      [co, si, 0, 0, -si, co, 0, 0, 0, 0, 1, 0, c.dx - co * c.dx + si * c.dy, c.dy - si * c.dx - co * c.dy, 0, 1]);
  return p.transform(m);
}

/// Hoja (forma de músculo) entre dos puntos.
Path leaf(Offset a, Offset b, double w) {
  final d = b - a, n = Offset(-d.dy, d.dx) / d.distance;
  final m1 = Offset.lerp(a, b, .35)!, m2 = Offset.lerp(a, b, .7)!;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..cubicTo((m1 + n * w * .62).dx, (m1 + n * w * .62).dy, (m2 + n * w * .52).dx, (m2 + n * w * .52).dy, b.dx, b.dy)
    ..cubicTo((m2 - n * w * .52).dx, (m2 - n * w * .52).dy, (m1 - n * w * .62).dx, (m1 - n * w * .62).dy, a.dx, a.dy)
    ..close();
}

Path svg(String d) {
  // Mini intérprete de paths SVG (M, L, C, Q, Z absolutos).
  final p = Path();
  final tk = RegExp(r'[MLCQZ]|-?\d*\.?\d+').allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  String cmd = 'M';
  double n() => double.parse(tk[i++]);
  while (i < tk.length) {
    if (RegExp(r'[MLCQZ]').hasMatch(tk[i])) cmd = tk[i++];
    switch (cmd) {
      case 'M':
        p.moveTo(n(), n());
        cmd = 'L';
      case 'L':
        p.lineTo(n(), n());
      case 'C':
        p.cubicTo(n(), n(), n(), n(), n(), n());
      case 'Q':
        p.quadraticBezierTo(n(), n(), n(), n());
      case 'Z':
        p.close();
    }
  }
  return p;
}

Path unionAll(Iterable<Path> ps) {
  Path? out;
  for (final p in ps) {
    out = out == null ? p : Path.combine(PathOperation.union, out, p);
  }
  return out ?? Path();
}

