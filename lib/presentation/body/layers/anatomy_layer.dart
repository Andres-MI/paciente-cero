import 'dart:ui';

import '../geometry/anatomy.dart';
import '../styles/body_style.dart';
import 'body_layer.dart';

/// Cuerpo estático. Se graba una vez por silueta y estilo y luego se reutiliza.
class AnatomyLayer extends BodyLayer {
  AnatomyLayer();

  final Map<(Anatomy, String), Picture> _cache = {};

  @override
  LayerSpace get space => LayerSpace.body;

  @override
  void paint(Canvas c, Size size, BodyScene s) => c.drawPicture(_picture(s.anatomy, s.style));

  Picture _picture(Anatomy a, BodyStyle style) => _cache.putIfAbsent((a, style.id), () {
        final rec = PictureRecorder();
        style.paintAnatomy(Canvas(rec), a);
        return rec.endRecording();
      });
}
