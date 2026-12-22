import 'package:paciente_cero/domain/game.dart';
import 'package:paciente_cero/domain/repositories.dart';

/// Repositorios en memoria para probar sin almacenamiento real.
class MemoryGameRepository implements GameRepository {
  Game? saved;

  @override
  Future<Game?> load() async => saved?.phase == Phase.play ? saved : null;

  @override
  Future<void> save(Game game) async => saved = game;

  @override
  Future<void> clear() async => saved = null;
}

class MemoryPreferencesRepository implements PreferencesRepository {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
