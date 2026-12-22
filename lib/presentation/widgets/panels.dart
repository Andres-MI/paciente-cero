import 'package:material_ui/material_ui.dart';

import '../../domain/game.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import 'common.dart';

String pct(double v) => '${(v * 100).round()} %';

class StatsPanel extends StatelessWidget {
  const StatsPanel(this.g, {super.key});
  final Game g;
  @override
  Widget build(BuildContext context) {
    final cureLabel = g.treat
        ? 'Tratamiento activo'
        : g.curing
            ? 'Tratamiento en desarrollo'
            : 'Tratamiento: nadie lo busca aún';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(g.name, style: display(22, weight: 700)),
      const SizedBox(height: 4),
      Text('${g.ty.name} · paciente ${g.df.name.toLowerCase()}', style: body(14, color: AppColors.mut)),
      const SizedBox(height: 8),
      StatBar('Infección media', g.infection, Palette.pathogen(g.type)),
      StatBar('Vida del paciente', g.hp / 100, AppColors.red),
      StatBar(cureLabel, g.cure, AppColors.cure),
      StatBar('Respuesta inmune', g.alert, AppColors.immune),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _Mini(Icons.thermostat_rounded, '${g.temp.toStringAsFixed(1).replaceAll('.', ',')} °C', g.temp >= 38 ? AppColors.red : AppColors.mut),
        _Mini(Icons.hub_rounded, '${g.reached}/15 órganos', Palette.pathogen(g.type)),
        _Mini(g.sealed ? Icons.lock_rounded : Icons.lock_open_rounded, g.sealed ? 'Cerebro sellado' : 'Cerebro abierto',
            g.sealed ? AppColors.cure : AppColors.mut),
      ]),
    ]);
  }
}

class _Mini extends StatelessWidget {
  const _Mini(this.icon, this.text, this.color);
  final IconData icon;
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(text, style: body(13, color: AppColors.ink)),
        ]),
      );
}

class OrganPanel extends StatelessWidget {
  const OrganPanel(this.g, {super.key});
  final Game g;
  @override
  Widget build(BuildContext context) {
    final k = g.sel;
    if (k == null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Órgano', style: body(15, color: AppColors.mut, weight: 600)),
        const SizedBox(height: 6),
        Text('Toca un órgano del mapa para ver su estado, sus defensas y por qué rutas puedes llegar a él.',
            style: body(15, color: AppColors.mut)),
      ]);
    }
    final o = g.org[k]!, d = organs[k]!;
    final st = o.d > .95
        ? 'Destruido'
        : o.i > 0
            ? 'Infectado'
            : o.e
                ? 'Limpio (te han echado)'
                : 'Sano';
    final im = d.imm > 1.2
        ? 'muy altas'
        : d.imm > .85
            ? 'altas'
            : d.imm > .55
                ? 'medias'
                : 'bajas';
    final cx = <Widget>[];
    for (final (a, b, r) in edges) {
      if (a != k && b != k) continue;
      final y = a == k ? b : a;
      var ok = (g.x.r[r] ?? 0) > 0;
      var why = ok ? 'abierta' : 'necesitas ${routes[r]!.need}';
      if (k == 'cer' || y == 'cer') {
        if (r == 'sangre') {
          ok = g.brainFactor(r) > 0;
          why = ok
              ? 'abierta'
              : g.sealed
                  ? 'sellada: necesitas Caballo de Troya'
                  : 'necesitas Cruce de barrera';
        } else if (ok) {
          why = g.sealed ? 'abierta, muy difícil' : 'abierta, difícil';
        }
      }
      cx.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 5, right: 8),
              decoration: BoxDecoration(color: Palette.route(r), shape: BoxShape.circle)),
          Expanded(child: Text('${organs[y]!.name} · ${routes[r]!.name}', style: body(14))),
          const SizedBox(width: 8),
          Flexible(
              child: Text(why,
                  textAlign: TextAlign.end, style: body(13, color: ok ? Palette.pathogen(g.type) : AppColors.mut, weight: ok ? 600 : 400))),
        ]),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(d.name, style: display(22, weight: 700)),
      const SizedBox(height: 4),
      Text('$st · defensas $im · pesa un ${d.weight} % del organismo', style: body(14, color: AppColors.mut)),
      const SizedBox(height: 6),
      StatBar('Infectado', o.i, Palette.pathogen(g.type)),
      StatBar('Destruido', o.d, const Color(0xFFB3384B)),
      const SizedBox(height: 6),
      Text(
          d.env +
              (k == 'cer'
                  ? (g.sealed ? ' Barrera hematoencefálica: SELLADA.' : ' Barrera hematoencefálica: abierta, por ahora.')
                  : ''),
          style: body(14, color: AppColors.mut)),
      const SizedBox(height: 10),
      FactBox(d.fact, color: Palette.pathogen(g.type)),
      const SizedBox(height: 14),
      Text('Conexiones', style: body(15, color: AppColors.mut, weight: 600)),
      ...cx,
    ]);
  }
}

class FactBox extends StatelessWidget {
  const FactBox(this.text, {super.key, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.panel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: .35)),
        ),
        child: Text.rich(TextSpan(style: body(15), children: [
          TextSpan(text: 'Dato real. ', style: body(15, color: color, weight: 600)),
          TextSpan(text: text),
        ])),
      );
}

class LogList extends StatelessWidget {
  const LogList(this.g, {super.key, this.max = 40});
  final Game g;
  final int max;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Diario del paciente', style: body(15, color: AppColors.mut, weight: 600)),
        const SizedBox(height: 4),
        for (final e in g.log.take(max))
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
            child: Text.rich(TextSpan(style: body(14, color: AppColors.mut), children: [
              TextSpan(text: 'Día ${e.day}  ', style: body(14, weight: 600)),
              TextSpan(text: e.text),
            ])),
          ),
      ]);
}
