import 'package:shared_preferences/shared_preferences.dart';

import '../domain/repositories.dart';

/// Preferencias del jugador en SharedPreferences.
class SharedPrefsPreferencesRepository implements PreferencesRepository {
  static const _prefix = 'paciente_cero_pref_';

  @override
  Future<String?> read(String key) async {
    try {
      return (await SharedPreferences.getInstance()).getString('$_prefix$key');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await (await SharedPreferences.getInstance()).setString('$_prefix$key', value);
    } catch (_) {}
  }
}
