import 'package:material_ui/material_ui.dart';

import '../../domain/game.dart';
import '../theme/palette.dart';
import 'geometry/anatomy.dart';
import 'layers/anatomy_layer.dart';
import 'layers/background_layer.dart';
import 'layers/barrier_layer.dart';
import 'layers/body_layer.dart';
import 'layers/bubbles_layer.dart';
import 'layers/highlight_layer.dart';
import 'layers/infection_layer.dart';
import 'layers/labels_layer.dart';
import 'layers/particles_layer.dart';
import 'layers/routes_layer.dart';
import 'layout/body_layout.dart';
import 'styles/body_style.dart';

/// Pila de capas por defecto, de atrás hacia delante.
final List<BodyLayer> defaultBodyLayers = [
  const BackgroundLayer(),
  AnatomyLayer(),
  const InfectionLayer(),
  const HighlightLayer(),
  const BarrierLayer(),
  const RoutesLayer(),
  const ParticlesLayer(),
  const BubblesLayer(),
  const LabelsLayer(),
];

/// Pinta el mapa del cuerpo componiendo capas. No conoce los detalles de
/// ninguna: solo les da la escena y el sistema de coordenadas que piden.
class BodyPainter extends CustomPainter {
  BodyPainter({required this.game, required this.style, List<BodyLayer>? layers, super.repaint})
      : layers = layers ?? defaultBodyLayers;

  final Game game;
  final BodyStyle style;
  final List<BodyLayer> layers;

  @override
  void paint(Canvas canvas, Size size) {
    final scene = BodyScene(
      game: game,
      anatomy: Anatomy.of(game.body),
      style: style,
      pathogenColor: Palette.pathogen(game.type),
      time: game.clock,
    );
    final fit = BodyFit(size);
    for (final layer in layers) {
      canvas.save();
      final Size space;
      switch (layer.space) {
        case LayerSpace.screen:
          space = size;
        case LayerSpace.canvas:
          canvas.translate(fit.dx, fit.dy);
          canvas.scale(fit.scale);
          space = const Size(BodyLayout.width, BodyLayout.height);
        case LayerSpace.body:
          canvas.translate(fit.dx, fit.dy);
          canvas.scale(fit.scale);
          canvas.translate(BodyLayout.bodyX, 0);
          space = const Size(400, 780);
      }
      layer.paint(canvas, space, scene);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BodyPainter old) => old.game != game || old.style != style || old.layers != layers;
}
