import 'package:material_ui/material_ui.dart';

import '../body/styles/style_registry.dart';
import '../theme/theme.dart';

/// Selector de estilo visual del mapa.
class StylePicker extends StatelessWidget {
  const StylePicker({super.key, required this.value, required this.accent, required this.onChanged});
  final BodyStyle value;
  final Color accent;
  final ValueChanged<BodyStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final s in BodyStyles.all)
        Tooltip(
          message: s.description,
          child: ChoiceChip(
            label: Text(s.name),
            selected: s.id == value.id,
            showCheckmark: false,
            onSelected: (_) => onChanged(s),
            selectedColor: accent,
            backgroundColor: AppColors.panel,
            labelStyle: body(14, color: s.id == value.id ? AppColors.bg : AppColors.ink, weight: s.id == value.id ? 700 : 500),
            side: BorderSide(color: s.id == value.id ? accent : AppColors.line),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          ),
        ),
    ]);
  }
}
