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

/// Barra de progreso con etiqueta.
class StatBar extends StatelessWidget {
  const StatBar(this.label, this.value, this.color, {super.key, this.text, this.compact = false, this.second, this.secondColor});
  final String label;
  final double value;
  final Color color;
  final String? text;
  final bool compact;
  final double? second;
  final Color? secondColor;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 2 : 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Expanded(child: Text(label, style: body(compact ? 13 : 14, color: AppColors.mut), overflow: TextOverflow.ellipsis)),
          Text(text ?? '${(v * 100).round()} %', style: body(compact ? 13 : 14, weight: 600)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: compact ? 6 : 8,
            child: Stack(children: [
              Container(color: const Color(0xFF17343C)),
              FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Color.lerp(color, Colors.black, .25)!, color]),
                    boxShadow: [BoxShadow(color: color.withValues(alpha: .6), blurRadius: 6)],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class Chip2 extends StatelessWidget {
  const Chip2(this.text, {super.key, this.color, this.icon});
  final String text;
  final Color? color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.panel2,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 16, color: color ?? AppColors.mut), const SizedBox(width: 6)],
          Text(text, style: body(14, color: color ?? AppColors.ink, weight: 600)),
        ]),
      );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.panel2.withValues(alpha: .7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: child,
      );
}
