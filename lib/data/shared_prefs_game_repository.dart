import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/game.dart';
import '../domain/repositories.dart';
import 'game_serializer.dart';

/// Guarda la partida en SharedPreferences como JSON.
class SharedPrefsGameRepository implements GameRepository {
  static const _key = 'paciente_cero_save_v1';

  @override
  Future<Game?> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(_key);
      if (s == null) return null;
      final g = GameSerializer.fromJson(jsonDecode(s) as Map<String, dynamic>);
      return g != null && g.phase == Phase.play ? g : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Game g) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (g.phase == Phase.play) {
        await p.setString(_key, jsonEncode(GameSerializer.toJson(g)));
      } else {
        await p.remove(_key);
      }
    } catch (_) {}
  }

  @override
  Future<void> clear() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_key);
    } catch (_) {}
  }
}
