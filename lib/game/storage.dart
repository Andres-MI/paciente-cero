import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'engine.dart';

/// Guarda y recupera la partida en curso.
class Storage {
  static const _key = 'paciente_cero_save_v1';

  static Future<Game?> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(_key);
      if (s == null) return null;
      final g = Game.fromJson(jsonDecode(s) as Map<String, dynamic>);
      return g != null && g.phase == Phase.play ? g : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(Game g) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (g.phase == Phase.play) {
        await p.setString(_key, jsonEncode(g.toJson()));
      } else {
        await p.remove(_key);
      }
    } catch (_) {}
  }

  static Future<void> clear() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_key);
    } catch (_) {}
  }
}
