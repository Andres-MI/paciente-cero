import 'package:material_ui/material_ui.dart';

import '../domain/repositories.dart';
import 'screens/start_screen.dart';
import 'state/view_settings.dart';
import 'theme/theme.dart';

/// Raíz de la interfaz. Recibe sus dependencias desde `main.dart`.
class PacienteCeroApp extends StatelessWidget {
  const PacienteCeroApp({super.key, required this.games, required this.settings});

  final GameRepository games;
  final ViewSettings settings;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paciente Cero',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: StartScreen(games: games, settings: settings),
    );
  }
}
