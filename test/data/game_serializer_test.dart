import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paciente_cero/data/game_serializer.dart';

import '../support/simulate.dart';

void main() {
  test('guardar y cargar conserva el estado', () {
    final g = simulate('parasito', 'easy', 'int', const ['t_bl1', 's_fat'], 3);
    final copy = GameSerializer.fromJson(jsonDecode(jsonEncode(GameSerializer.toJson(g))) as Map<String, dynamic>)!;
    expect(copy.t, g.t);
    expect(copy.own, g.own);
    expect(copy.body, g.body);
    expect(copy.org['int']!.d, g.org['int']!.d);
  });

  test('las partidas antiguas con "sil" se siguen cargando', () {
    final g = simulate('virus', 'norm', 'gar', const [], 1);
    final j = GameSerializer.toJson(g)
      ..remove('body')
      ..['sil'] = 'hombre';
    expect(GameSerializer.fromJson(j)!.body, 'hombre');
  });
}
