import 'package:material_ui/material_ui.dart';

import '../../domain/game.dart';
import '../theme/palette.dart';
import 'panels.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Pantalla de evolución: mejoras por pestañas y detalle.
class EvolutionView extends StatefulWidget {
  const EvolutionView(this.g, {super.key});
  final Game g;
  @override
  State<EvolutionView> createState() => _EvolutionViewState();
}

class _EvolutionViewState extends State<EvolutionView> {
  String tab = 't';
  String? sel;

  Game get g => widget.g;

  List<String> _effects(Trait t) {
    final e = t.eff, out = <String>[];
    for (final k in e.r.keys) {
      out.add('${g.ty.routes.containsKey(k) ? 'Refuerza' : 'Abre'} ${routes[k]!.name.toLowerCase()}');
    }
    for (final k in e.rb.keys) {
      out.add('Más contagio por ${routes[k]!.name.toLowerCase()}');
    }
    if (e.v > 0) out.add('Visibilidad +${e.v.toString().replaceAll('.', ',')}');
    if (e.dm > 0) out.add('Daño en todo el cuerpo');
    if (e.od.isNotEmpty) out.add('Daño en ${e.od.keys.map((k) => organs[k]!.name.toLowerCase()).join(', ')}');
    if (e.sp > 0) out.add('Crece más rápido');
    if (e.ac > 0) out.add('Resiste el ácido');
    if (e.he > 0) out.add('Resiste la fiebre');
    if (e.ev > 0) out.add('Evade defensas');
    if (e.dr > 0) out.add('Resiste ${g.ty.drug}');
    if (e.bbb > 0) out.add('Entra al cerebro por la sangre');
    if (e.lat > 0) out.add('Menos visible');
    if (e.pm > 0) out.add('Más ADN');
    if (e.st > 0) out.add('Dispara la respuesta inmune');
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final pc = Palette.pathogen(g.type);
    final list = traits.where((t) => t.tab == tab).toList();
    final cur = traitById[sel] ?? list.first;
    if (cur.tab != tab) sel = null;
    final t = cur.tab == tab ? cur : list.first;
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth > 720;
      final grid = GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: wide ? 200 : 210, mainAxisExtent: 74, crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemCount: list.length,
        itemBuilder: (_, i) => _tile(list[i], list[i].id == t.id, pc),
      );
      final detail = _detail(t, pc);
      return Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Row(children: [
            Expanded(child: Text('Evolución', style: display(24))),
            Chip2('ADN ${g.pts}', color: pc, icon: Icons.bubble_chart_rounded),
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded), tooltip: 'Volver'),
          ]),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            for (final e in tabs.entries)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(e.value, style: body(15, weight: 600, color: e.key == tab ? AppColors.bg : AppColors.ink)),
                  selected: e.key == tab,
                  showCheckmark: false,
                  selectedColor: pc,
                  backgroundColor: AppColors.panel2,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  onSelected: (_) => setState(() {
                    tab = e.key;
                    sel = null;
                  }),
                ),
              ),
          ]),
        ),
        const Divider(height: 20),
        Expanded(
          child: wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: grid),
                  Container(width: 1, color: AppColors.line),
                  SizedBox(width: 340, child: SingleChildScrollView(padding: const EdgeInsets.all(18), child: detail)),
                ])
              : Column(children: [
                  Expanded(child: grid),
                  Container(height: 1, color: AppColors.line),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: c.maxHeight * .48),
                    child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: detail),
                  ),
                ]),
        ),
      ]);
    });
  }

  Widget _tile(Trait t, bool current, Color pc) {
    final own = g.owns(t.id), lock = !own && !g.reqOk(t);
    final afford = !own && !lock && g.pts >= g.cost(t);
    return Opacity(
      opacity: lock ? .45 : 1,
      child: Material(
        color: own ? Color.lerp(AppColors.panel2, pc, .22) : AppColors.panel2,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => sel = t.id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: current ? Colors.white : own ? pc : AppColors.line, width: current ? 2 : 1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(t.name, style: body(14, weight: 600), maxLines: 2, overflow: TextOverflow.ellipsis),
              Row(children: [
                if (own) Icon(Icons.check_circle_rounded, size: 14, color: pc),
                if (lock) const Icon(Icons.lock_rounded, size: 14, color: AppColors.mut),
                if (own || lock) const SizedBox(width: 4),
                Text(own ? 'Adquirido' : lock ? 'Bloqueado' : '${g.cost(t)} ADN',
                    style: body(13, color: afford ? pc : AppColors.mut, weight: afford ? 600 : 400)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _detail(Trait t, Color pc) {
    final own = g.owns(t.id), c = g.cost(t), deps = g.dependents(t);
    Widget action;
    if (own) {
      action = t.tab == 's'
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
                onPressed: deps.isEmpty && g.pts >= 2 ? () => setState(() => g.devolve(t)) : null,
                child: const Text('Revertir síntoma · 2 ADN'),
              ),
              if (deps.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('No puedes revertirlo: lo necesita ${deps.map((d) => d.name).join(', ')}.', style: body(14, color: AppColors.mut)),
                ),
            ])
          : Text('Ya lo tienes.', style: body(14, color: AppColors.mut));
    } else if (!g.reqOk(t)) {
      action = Text('Requiere: ${t.req.where((q) => !g.owns(q)).map((q) => traitById[q]!.name).join(', ')}.',
          style: body(14, color: AppColors.mut));
    } else {
      action = FilledButton(
        style: FilledButton.styleFrom(
            backgroundColor: pc, foregroundColor: AppColors.bg, minimumSize: const Size(0, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        onPressed: g.pts >= c ? () => setState(() => g.buy(t)) : null,
        child: Text(g.pts >= c ? 'Evolucionar · $c ADN' : 'Te faltan ${c - g.pts} ADN', style: body(16, weight: 700, color: g.pts >= c ? AppColors.bg : AppColors.mut)),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(t.name, style: display(20, weight: 700)),
      const SizedBox(height: 10),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final e in _effects(t))
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(99), border: Border.all(color: AppColors.line)),
            child: Text(e, style: body(13, color: AppColors.mut)),
          ),
      ]),
      const SizedBox(height: 10),
      Text(t.desc, style: body(15)),
      const SizedBox(height: 10),
      FactBox(t.fact, color: pc),
      const SizedBox(height: 14),
      action,
    ]);
  }
}
