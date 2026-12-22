import 'game.dart';

/// Guarda la partida en curso. La capa de datos lo implementa.
abstract interface class GameRepository {
  /// Partida guardada en juego, o null si no hay ninguna válida.
  Future<Game?> load();
  Future<void> save(Game game);
  Future<void> clear();
}

/// Preferencias del jugador que no forman parte de la partida.
abstract interface class PreferencesRepository {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}
