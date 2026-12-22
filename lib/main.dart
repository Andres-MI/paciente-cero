import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/shared_prefs_game_repository.dart';
import 'data/shared_prefs_preferences_repository.dart';
import 'presentation/app.dart';
import 'presentation/state/view_settings.dart';
import 'presentation/theme/theme.dart';

/// Punto de composición: aquí se eligen las implementaciones concretas.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.panel,
  ));
  final settings = ViewSettings(SharedPrefsPreferencesRepository());
  await settings.load();
  runApp(PacienteCeroApp(games: SharedPrefsGameRepository(), settings: settings));
}
