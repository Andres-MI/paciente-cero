import 'package:material_ui/material_ui.dart';

class AppColors {
  static const bg = Color(0xFF050D10);
  static const panel = Color(0xFF0B1A1F);
  static const panel2 = Color(0xFF112830);
  static const line = Color(0xFF1C3A44);
  static const ink = Color(0xFFE6F3F5);
  static const mut = Color(0xFF8DAEB6);
  static const red = Color(0xFFFF4D5E);
  static const cure = Color(0xFF5EC8FF);
  static const immune = Color(0xFFD9CCFF);
}

TextStyle display(double size, {Color color = AppColors.ink, double weight = 800}) => TextStyle(
    fontFamily: 'Unbounded', fontSize: size, height: 1.05, color: color, fontVariations: [FontVariation('wght', weight)]);

TextStyle body(double size, {Color color = AppColors.ink, double weight = 400, double height = 1.4}) => TextStyle(
    fontFamily: 'Rubik', fontSize: size, height: height, color: color, fontVariations: [FontVariation('wght', weight)]);

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true, fontFamily: 'Rubik');
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      surface: AppColors.panel,
      primary: Color(0xFFC6FF3D),
      onPrimary: AppColors.bg,
      secondary: AppColors.cure,
    ),
    dividerColor: AppColors.line,
    textTheme: base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink, fontFamily: 'Rubik'),
  );
}
