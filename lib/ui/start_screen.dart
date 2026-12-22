import 'package:material_ui/material_ui.dart';

import '../game/data.dart';
import '../game/engine.dart';
import '../game/storage.dart';
import 'game_screen.dart';
import 'pathogen_icon.dart';
import 'theme.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});
  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> with SingleTickerProviderStateMixin {
  String type = 'virus', diff = 'norm', sil = 'neutra', style = 'translucido';
  final name = TextEditingController(text: 'Cepa K-42');
  late final AnimationController spin = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  Game? saved;

  @override
  void initState() {
    super.initState();
    Storage.load().then((g) {
      if (mounted) setState(() => saved = g);
    });
  }

  @override
  void dispose() {
    spin.dispose();
    name.dispose();
    super.dispose();
  }

  void _play(Game g) async {
    await Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, _, _) => GameScreen(game: g),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ));
    final s = await Storage.load();
    if (mounted) setState(() => saved = s);
  }

  @override
  Widget build(BuildContext context) {
    final pc = pathogens[type]!.color;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(center: Alignment(0, -.6), radius: 1.3, colors: [Color(0xFF0F2E38), AppColors.bg]),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 24, 20, 32), children: [
                Text('Paciente Cero', style: display(44)),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Text(
                      'Eres un patógeno recién llegado a un cuerpo humano. Invade órgano a órgano, evoluciona y lleva al paciente al colapso antes de que su sistema inmune y los médicos acaben contigo.',
                      style: body(17, color: AppColors.mut)),
                ),
                if (saved != null) ...[
                  const SizedBox(height: 18),
                  _Continue(game: saved!, onTap: () => _play(saved!)),
                ],
                const SizedBox(height: 24),
                Text('Elige tu patógeno', style: display(18, weight: 700)),
                const SizedBox(height: 12),
                LayoutBuilder(builder: (context, c) {
                  final cols = c.maxWidth > 860 ? 4 : c.maxWidth > 420 ? 2 : 1;
                  final w = (c.maxWidth - (cols - 1) * 12) / cols;
                  return Wrap(spacing: 12, runSpacing: 12, children: [
                    for (final e in pathogens.entries)
                      SizedBox(width: w, child: _TypeCard(id: e.key, t: e.value, on: e.key == type, spin: spin, onTap: () => setState(() => type = e.key))),
                  ]);
                }),
                const SizedBox(height: 24),
                Wrap(spacing: 20, runSpacing: 16, crossAxisAlignment: WrapCrossAlignment.end, children: [
                  SizedBox(
                    width: 280,
                    child: TextField(
                      controller: name,
                      maxLength: 24,
                      style: body(16),
                      decoration: InputDecoration(
                        labelText: 'Nombre del patógeno',
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.panel,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: pc, width: 2)),
                      ),
                    ),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text('Paciente', style: body(14, color: AppColors.mut)),
                    const SizedBox(height: 6),
                    SegmentedButton<String>(
                      segments: [for (final e in difficulties.entries) ButtonSegment(value: e.key, label: Text(e.value.name))],
                      selected: {diff},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) => setState(() => diff = s.first),
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? pc : AppColors.panel),
                        foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.bg : AppColors.ink),
                        minimumSize: const WidgetStatePropertyAll(Size(0, 46)),
                      ),
                    ),
                  ]),
                ]),
                const SizedBox(height: 8),
                Text(difficulties[diff]!.desc, style: body(14, color: AppColors.mut)),
                const SizedBox(height: 18),
                Text('Cuerpo', style: body(14, color: AppColors.mut)),
                const SizedBox(height: 6),
                if (diff == 'easy')
                  Text('El modo Niño usa siempre el cuerpo infantil.', style: body(14))
                else
                  SegmentedButton<String>(
                    segments: [for (final e in silhouettes.entries) ButtonSegment(value: e.key, label: Text(e.value))],
                    selected: {sil},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => setState(() => sil = s.first),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? pc : AppColors.panel),
                      foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.bg : AppColors.ink),
                      minimumSize: const WidgetStatePropertyAll(Size(0, 46)),
                    ),
                  ),
                const SizedBox(height: 18),
                Text('Estilo del mapa (se puede cambiar durante la partida)', style: body(14, color: AppColors.mut)),
                const SizedBox(height: 6),
                StylePicker(value: style, accent: pc, onChanged: (v) => setState(() => style = v)),
                const SizedBox(height: 20),
                Panel(
                  child: Text.rich(TextSpan(style: body(15, color: AppColors.mut), children: [
                    TextSpan(text: 'Cómo se gana. ', style: body(15, weight: 700)),
                    const TextSpan(
                        text: 'En la UCI las máquinas sustituyen a casi cualquier órgano: respirador, diálisis, ECMO. Para ganar tienes que destruir el 85 % del organismo, y el cerebro pesa un 16 %: sin él no hay victoria. Lástima que el cerebro sea famoso por cerrar la barrera hematoencefálica en cuanto nota el primer síntoma.\n\n'),
                    TextSpan(text: 'Cómo se pierde. ', style: body(15, weight: 700)),
                    const TextSpan(text: 'Si te eliminan de todos los órganos. Ojo: un órgano destruido del todo ya no te sirve para contagiar.'),
                  ])),
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: pc,
                      foregroundColor: AppColors.bg,
                      minimumSize: const Size(260, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      final n = name.text.trim().isEmpty ? 'Cepa K-42' : name.text.trim();
                      Storage.clear();
                      _play(Game(type: type, name: n, diff: diff, sil: sil, style: style));
                    },
                    child: Text('Elegir punto de entrada', style: body(17, color: AppColors.bg, weight: 700)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Continue extends StatelessWidget {
  const _Continue({required this.game, required this.onTap});
  final Game game;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final pc = game.ty.color;
    return Material(
      color: AppColors.panel,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: pc.withValues(alpha: .6))),
          child: Row(children: [
            PathogenIcon(game.type, pc, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Continuar partida', style: body(16, weight: 700, color: pc)),
                Text('${game.name} · día ${game.day} · paciente al ${game.hp.round()} %', style: body(14, color: AppColors.mut)),
              ]),
            ),
            Icon(Icons.play_arrow_rounded, color: pc, size: 32),
          ]),
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({required this.id, required this.t, required this.on, required this.spin, required this.onTap});
  final String id;
  final PathogenType t;
  final bool on;
  final Animation<double> spin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: on ? Color.lerp(AppColors.panel, t.color, .1) : AppColors.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: on ? t.color : AppColors.line, width: on ? 2 : 1),
        boxShadow: on ? [BoxShadow(color: t.color.withValues(alpha: .25), blurRadius: 24)] : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                AnimatedBuilder(animation: spin, builder: (_, _) => PathogenIcon(id, t.color, size: 64, spin: spin.value * 6.283)),
                const SizedBox(width: 14),
                Expanded(child: Text(t.name, style: display(20, color: t.color, weight: 700))),
              ]),
              const SizedBox(height: 8),
              Text(t.desc, style: body(14, color: AppColors.mut)),
              const SizedBox(height: 10),
              for (final (i, n) in ['Contagio', 'Resistencia', 'Sigilo'].indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    SizedBox(width: 92, child: Text(n, style: body(13, color: AppColors.mut))),
                    for (var k = 0; k < 5; k++)
                      Container(
                        width: 18,
                        height: 6,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: k < t.stats[i] ? t.color : const Color(0xFF17343C),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ]),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Selector de estilo visual del mapa.
class StylePicker extends StatelessWidget {
  const StylePicker({super.key, required this.value, required this.accent, required this.onChanged});
  final String value;
  final Color accent;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final e in visualStyles.entries)
        Tooltip(
          message: e.value.$2,
          child: ChoiceChip(
            label: Text(e.value.$1),
            selected: e.key == value,
            showCheckmark: false,
            onSelected: (_) => onChanged(e.key),
            selectedColor: accent,
            backgroundColor: AppColors.panel,
            labelStyle: body(14, color: e.key == value ? AppColors.bg : AppColors.ink, weight: e.key == value ? 700 : 500),
            side: BorderSide(color: e.key == value ? accent : AppColors.line),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          ),
        ),
    ]);
  }
}
