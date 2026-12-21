import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'ui/start_screen.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.panel,
  ));
  runApp(const PacienteCeroApp());
}

class PacienteCeroApp extends StatelessWidget {
  const PacienteCeroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paciente Cero',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const StartScreen(),
    );
  }
}
