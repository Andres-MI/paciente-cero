import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:paciente_cero/game/data.dart';
import 'package:paciente_cero/game/engine.dart';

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

void main() {
  test('todas las mejoras tienen requisitos válidos', () {
    for (final t in traits) {
      for (final q in t.req) {
        expect(traitById.containsKey(q), isTrue, reason: '${t.id} -> $q');
      }
    }
  });

  test('una buena estrategia puede ganar con el virus', () {
    const plan = ['t_air1', 's_fat', 't_ne1', 't_bl1', 't_ly1', 's_inf', 't_dig1', 'h_he1', 'h_ev1', 't_ur', 't_ti1', 'h_dr1',
      's_hep', 's_mio', 's_neu', 's_nef', 's_nec', 'h_dr2', 's_sep', 's_men', 's_ost', 't_ne2', 'h_ev2', 's_hem', 't_bl2', 's_tor', 's_cid'];
    var wins = 0;
    for (var s = 0; s < 6; s++) {
      final g = simulate('virus', 'norm', 'gar', plan, s);
      expect(g.phase, Phase.end);
      if (g.end == 'win') wins++;
    }
    expect(wins, greaterThan(2));
  });

  test('sin evolucionar el patógeno acaba erradicado o estancado sin ganar', () {
    final g = simulate('bacteria', 'hard', 'pie', const [], 1);
    expect(g.end, isNot('win'));
  });

  test('el cerebro se sella con síntomas y bloquea la sangre sin Caballo de Troya', () {
    final g = Game(type: 'virus', name: 'T', diff: 'norm', rng: Random(1));
    g.pts = 999;
    for (final id in ['t_bl1', 'h_bbb1']) {
      g.buy(traitById[id]!);
    }
    expect(g.brainFactor('sangre'), greaterThan(0));
    g.sealed = true;
    expect(g.brainFactor('sangre'), 0);
    g.buy(traitById['h_bbb2']!);
    expect(g.brainFactor('sangre'), greaterThan(0));
  });

  test('guardar y cargar conserva el estado', () {
    final g = simulate('parasito', 'easy', 'int', const ['t_bl1', 's_fat'], 3);
    final copy = Game.fromJson(g.toJson())!;
    expect(copy.t, g.t);
    expect(copy.own, g.own);
    expect(copy.org['int']!.d, g.org['int']!.d);
  });
}
