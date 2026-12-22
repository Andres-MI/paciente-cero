import 'package:material_ui/material_ui.dart';

import '../../domain/game.dart';
import 'body_hit_test.dart';
import 'body_painter.dart';
import 'layout/body_layout.dart';
import 'styles/body_style.dart';

/// Mapa interactivo del cuerpo. Solo informa de los toques: no cambia la partida.
class BodyView extends StatelessWidget {
  const BodyView({
    super.key,
    required this.game,
    required this.style,
    required this.frame,
    required this.onOrgan,
    required this.onBubble,
  });

  final Game game;
  final BodyStyle style;
  final Listenable frame;
  final ValueChanged<String> onOrgan;
  final ValueChanged<Bubble> onBubble;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final size = c.biggest;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => switch (hitTestBody(game, BodyFit(size).toCanvas(d.localPosition))) {
          BubbleHit(:final bubble) => onBubble(bubble),
          OrganHit(:final organ) => onOrgan(organ),
          null => null,
        },
        child: CustomPaint(size: size, painter: BodyPainter(game: game, style: style, repaint: frame)),
      );
    });
  }
}
