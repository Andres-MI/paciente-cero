import 'dart:math';

import 'package:paciente_cero/domain/game.dart';

/// Juega una partida con una lista de compras fija y devuelve la partida.
Game simulate(String type, String diff, String entry, List<String> plan, int seed) {
  final g = Game(type: type, name: 'Test', diff: diff, rng: Random(seed));
  g.begin(entry);
  for (var i = 0; i < 24 * 200 && g.phase == Phase.play; i++) {
    final next = plan.where((id) => !g.owns(id)).firstOrNull;
    if (next != null) g.buy(traitById[next]!);
    g.tick();
    for (final b in [...g.bubbles]) {
      g.collect(b);
    }
  }
  return g;
}
