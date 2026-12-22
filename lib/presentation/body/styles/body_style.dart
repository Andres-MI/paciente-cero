import 'dart:math';
import 'dart:ui';

import '../../theme/color_utils.dart';
import '../geometry/anatomy.dart';

/// Un estilo visual del mapa del cuerpo.
///
/// Para crear un estilo nuevo: extiende esta clase en un archivo propio,
/// implementa [paintBackground] y [paintAnatomy], sobrescribe lo que quieras
/// cambiar de la infección y regístralo en `style_registry.dart`.
abstract class BodyStyle {
  const BodyStyle();

  /// Identificador estable (se guarda en las preferencias).
  String get id;
  String get name;
  String get description;

  /// Fondo de toda la vista (coordenadas de pantalla). [t] es el reloj en segundos.
  void paintBackground(Canvas c, Size size, double t);

  /// Cuerpo estático (coordenadas del cuerpo). Se graba una vez por silueta.
  void paintAnatomy(Canvas c, Anatomy a);

  /// Color de la infección a partir del color del patógeno.
  Color infectionColor(Color pathogen) => pathogen;

  /// Si se tiñe todo el órgano infectado además de las colonias.
  bool get tintsInfectedOrgan => true;

  /// Una colonia de infección de radio [r] centrada en [p].
  void paintColony(Canvas c, Offset p, double r, Color ic) {
    c.drawCircle(p, r * 1.5, Paint()..color = ic.withValues(alpha: .22));
    c.drawCircle(p, r, Paint()..color = ic.withValues(alpha: .55));
    c.drawCircle(p, r * .4, Paint()..color = lighten(ic, .6).withValues(alpha: .8));
  }

  /// Capa extra sobre un órgano infectado (ya recortada a su forma visible).
  /// [colonies] son las colonias crecidas con su radio actual.
  void paintInfectedArea(Canvas c, Rect bounds, List<(Offset, double)> colonies, double infection, Color ic) {}

  // ---- Ayudas para las subclases

  /// Recorre las piezas de los órganos (sin la piel) en orden de dibujo.
  Iterable<(String, Part)> organParts(Anatomy a) sync* {
    for (final k in Anatomy.drawOrder) {
      if (k == 'pie') continue;
      for (final p in a.parts[k]!) {
        yield (k, p);
      }
    }
  }

  /// Dibuja los trazos de detalle, con sus colores o teñidos con [tint].
  void paintDetails(Canvas c, Anatomy a, {Color? tint, double maxWidth = 99, double alpha = 1, Set<String> skip = const {}}) {
    for (final k in Anatomy.drawOrder) {
      if (skip.contains(k)) continue;
      for (final d in a.details[k] ?? const <Detail>[]) {
        c.drawPath(d.path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = min(d.width, maxWidth)
          ..color = tint == null ? d.color : tint.withValues(alpha: tint.a * alpha * d.color.a));
      }
    }
  }

  /// Contorno discontinuo de un trazado.
  void paintDashed(Canvas c, Path p, Paint paint, {double dash = 4, double gap = 3}) {
    for (final m in p.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash + gap) {
        c.drawPath(m.extractPath(d, min(d + dash, m.length)), paint);
      }
    }
  }
}
