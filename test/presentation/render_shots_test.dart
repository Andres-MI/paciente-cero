import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paciente_cero/domain/game.dart';
import 'package:paciente_cero/presentation/body/body_painter.dart';
import 'package:paciente_cero/presentation/body/styles/style_registry.dart';

// Genera capturas del cuerpo para revisión visual (SHOTS=dir flutter test ...).
void main() {
  final dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  for (final (style, sil, diff) in [
    ('translucido', 'neutra', 'norm'), ('translucido', 'hombre', 'norm'), ('translucido', 'mujer', 'norm'), ('translucido', 'neutra', 'easy'),
    ('holograma', 'neutra', 'norm'), ('rayos', 'neutra', 'norm'), ('termica', 'neutra', 'norm'), ('mapa', 'neutra', 'norm'),
  ]) {
    testWidgets('shot $style $sil $diff', (t) async {
      final g = Game(type: 'virus', name: 'X', diff: diff, body: sil);
      g.begin('gar');
      g.org['gar']!.i = .9;
      g.org['pul']!.i = .75;
      g.org['cor']!.i = .3;
      g.org['hig']!.d = .35;
      final key = GlobalKey();
      await t.binding.setSurfaceSize(const Size(520, 790));
      await t.pumpWidget(MaterialApp(home: RepaintBoundary(key: key, child: CustomPaint(size: const Size(520, 790), painter: BodyPainter(game: g, style: BodyStyles.byId(style))))));
      await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage(pixelRatio: 1);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/${style}_${sil}_$diff.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    });
  }
}
