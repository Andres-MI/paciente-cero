import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/game.dart';
import '../../domain/repositories.dart';
import '../body/body_view.dart';
import '../body/styles/style_registry.dart';
import '../state/game_listenable.dart';
import '../state/view_settings.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/evolution.dart';
import '../widgets/panels.dart';
import '../widgets/common.dart';
import '../widgets/pathogen_icon.dart';

const _msPerTick = {1: 200.0, 2: 100.0, 4: 45.0};

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.game, required this.games, required this.settings});
  final Game game;
  final GameRepository games;
  final ViewSettings settings;
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_onFrame);
  final _frame = ValueNotifier<int>(0);
  Duration _last = Duration.zero;
  double _acc = 0, _sinceUi = 0;
  int _lastSavedDay = 0;
  bool _endShown = false, _sheetOpen = false;

  Game get g => widget.game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (g.phase == Phase.entry) {
      g.toast = Toast('Elige el punto de entrada',
          'Garganta, pulmones, piel, estómago, intestino o vejiga. Cada uno abre caminos distintos.', false, 0);
    } else if (g.phase == Phase.play) {
      g.speed = 0;
      g.toast = const Toast('Partida en pausa', 'Pulsa 1× para continuar.', false, 0);
    }
    _ticker.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.games.save(g);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused || s == AppLifecycleState.inactive) {
      if (g.phase == Phase.play) g.setSpeed(0);
      widget.games.save(g);
    }
  }

  void _onFrame(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1000).clamp(0, 250).toDouble();
    _last = now;
    g.clock = now.inMicroseconds / 1e6;
    if (g.phase == Phase.play && g.speed > 0) {
      _acc += dt;
      final ms = _msPerTick[g.speed]!;
      var n = 0;
      while (_acc >= ms && n < 6 && g.phase == Phase.play) {
        g.tick();
        _acc -= ms;
        n++;
      }
      if (n >= 6) _acc = 0;
      _sinceUi += dt;
      if (n > 0 && _sinceUi > 120) {
        _sinceUi = 0;
        g.refresh();
      }
      if (g.day != _lastSavedDay) {
        _lastSavedDay = g.day;
        widget.games.save(g);
      }
    } else {
      _acc = 0;
    }
    g.prune();
    if (g.phase == Phase.end && !_endShown) {
      _endShown = true;
      g.refresh();
      widget.games.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) => _showEnd());
    }
    _frame.value++;
  }

  void _onOrgan(String k) {
    if (g.phase == Phase.entry) {
      if (entries.containsKey(k)) {
        g.begin(k);
      } else {
        g.toast = Toast('Por ahí no se entra', 'Elige uno de los órganos marcados.', false, g.clock);
      }
      return;
    }
    g.select(k);
    if (k == 'cer' && g.sealed && !g.org['cer']!.e) {
      g.toast = Toast('Cerrado', 'Ni con cita previa.', true, g.clock);
    }
    if (MediaQuery.sizeOf(context).width < 900) _openSheet(organ: true);
  }

  Future<void> _openSheet({required bool organ}) async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.panel,
      barrierColor: Colors.black26,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: organ ? .5 : .7,
        minChildSize: .25,
        maxChildSize: .92,
        builder: (_, sc) => ListenableBuilder(
          listenable: g.listenable,
          builder: (_, _) => ListView(controller: sc, padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
            Center(
              child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(2))),
            ),
            if (organ) ...[OrganPanel(g), const Divider(height: 32)],
            StatsPanel(g),
            const Divider(height: 32),
            LogList(g),
          ]),
        ),
      ),
    );
    _sheetOpen = false;
  }

  Future<void> _openEvolution() async {
    if (g.phase != Phase.play) return;
    final was = g.speed;
    g.setSpeed(0);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final view = ListenableBuilder(listenable: g.listenable, builder: (_, _) => EvolutionView(g));
    if (wide) {
      await showDialog(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: AppColors.panel,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: AppColors.line)),
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 980, maxHeight: 760), child: view),
        ),
      );
    } else {
      await Navigator.of(context).push(MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => Scaffold(backgroundColor: AppColors.panel, body: SafeArea(child: view)),
      ));
    }
    g.setSpeed(was == 0 ? 1 : was);
  }

  void _showEnd() {
    final win = g.end == 'win';
    final pc = Palette.pathogen(g.type);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: pc.withValues(alpha: .5))),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              PathogenIcon(g.type, win ? pc : AppColors.mut, size: 88),
              const SizedBox(height: 10),
              Text(win ? 'Muerte cerebral confirmada' : '${g.name} ha sido erradicado',
                  textAlign: TextAlign.center, style: display(28, color: win ? pc : AppColors.ink)),
              const SizedBox(height: 12),
              Text(
                win
                    ? '${g.name} ha llevado al paciente al fallo multiorgánico en ${g.day} días. La UCI no pudo hacer nada.'
                    : g.treat
                        ? 'El tratamiento ha funcionado. El paciente se recupera y lo contará en todas las cenas familiares.'
                        : 'El sistema inmune te ha barrido sin necesidad de médicos. El paciente ni se enteró.',
                textAlign: TextAlign.center,
                style: body(16, color: AppColors.mut),
              ),
              const SizedBox(height: 18),
              Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
                for (final (a, b) in [
                  ('${g.day}', 'días'),
                  ('${g.reached}/15', 'órganos alcanzados'),
                  ('${(100 - g.hp).round()} %', 'daño al organismo'),
                  ('${(g.cure * 100).round()} %', 'tratamiento'),
                ])
                  Container(
                    width: 104,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.panel2, borderRadius: BorderRadius.circular(14)),
                    child: Column(children: [
                      Text(a, style: display(22)),
                      const SizedBox(height: 4),
                      Text(b, textAlign: TextAlign.center, style: body(12, color: AppColors.mut)),
                    ]),
                  ),
              ]),
              const SizedBox(height: 22),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: pc, foregroundColor: AppColors.bg, minimumSize: const Size(220, 52)),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
                child: Text('Jugar otra vez', style: body(16, weight: 700, color: AppColors.bg)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final map = Stack(children: [
      Positioned.fill(
        child: ListenableBuilder(
          listenable: widget.settings,
          builder: (_, _) => BodyView(game: g, style: widget.settings.style, frame: _frame, onOrgan: _onOrgan, onBubble: g.collect),
        ),
      ),
      Positioned(left: 0, right: 0, top: 10, child: _ToastView(g: g, frame: _frame)),
    ]);
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: g.listenable,
          builder: (context, _) => Column(children: [
            _TopBar(g: g, settings: widget.settings, onBack: () => Navigator.pop(context)),
            Expanded(
              child: wide
                  ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(child: map),
                      Container(
                        width: 380,
                        decoration: const BoxDecoration(color: AppColors.panel, border: Border(left: BorderSide(color: AppColors.line))),
                        child: ListView(padding: const EdgeInsets.all(18), children: [
                          StatsPanel(g),
                          const Divider(height: 32),
                          OrganPanel(g),
                          const Divider(height: 32),
                          LogList(g),
                        ]),
                      ),
                    ])
                  : map,
            ),
            _BottomBar(g: g, wide: wide, onEvolve: _openEvolution, onStatus: () => _openSheet(organ: g.sel != null)),
          ]),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.g, required this.settings, required this.onBack});
  final Game g;
  final ViewSettings settings;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) {
    final pc = Palette.pathogen(g.type);
    final narrow = MediaQuery.sizeOf(context).width < 560;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
      decoration: const BoxDecoration(color: AppColors.panel, border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(children: [
        IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back_rounded), tooltip: 'Menú (se guarda la partida)'),
        PopupMenuButton<BodyStyle>(
          tooltip: 'Estilo del mapa',
          icon: const Icon(Icons.palette_outlined),
          color: AppColors.panel2,
          initialValue: settings.style,
          onSelected: settings.setStyle,
          itemBuilder: (_) => [
            for (final s in BodyStyles.all)
              PopupMenuItem(
                value: s,
                child: Row(children: [
                  Icon(s.id == settings.style.id ? Icons.radio_button_checked : Icons.radio_button_off,
                      size: 18, color: s.id == settings.style.id ? pc : AppColors.mut),
                  const SizedBox(width: 10),
                  Text(s.name, style: body(15)),
                ]),
              ),
          ],
        ),
        if (!narrow) ...[PathogenIcon(g.type, pc, size: 34), const SizedBox(width: 6)],
        if (!narrow) ...[
          Flexible(child: Text(g.name, style: display(16, color: pc, weight: 700), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(children: [
                Chip2(narrow ? 'Día ${g.day}' : 'Día ${g.day} · ${g.hour.toString().padLeft(2, '0')}:00'),
                const SizedBox(width: 8),
                Chip2('${g.pts}', color: pc, icon: Icons.bubble_chart_rounded),
                const SizedBox(width: 8),
                _Speed(g: g, narrow: narrow),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Speed extends StatelessWidget {
  const _Speed({required this.g, this.narrow = false});
  final Game g;
  final bool narrow;
  @override
  Widget build(BuildContext context) {
    final pc = Palette.pathogen(g.type);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: AppColors.panel2, borderRadius: BorderRadius.circular(99), border: Border.all(color: AppColors.line)),
      child: Row(children: [
        for (final s in [0, 1, 2, 4])
          GestureDetector(
            onTap: () => g.setSpeed(s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: narrow ? 40 : 44,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: g.speed == s ? pc : Colors.transparent, borderRadius: BorderRadius.circular(99)),
              child: s == 0
                  ? Icon(Icons.pause_rounded, size: 20, color: g.speed == s ? AppColors.bg : AppColors.ink)
                  : Text('$s×', style: body(14, weight: 700, color: g.speed == s ? AppColors.bg : AppColors.ink)),
            ),
          ),
      ]),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.g, required this.wide, required this.onEvolve, required this.onStatus});
  final Game g;
  final bool wide;
  final VoidCallback onEvolve, onStatus;
  @override
  Widget build(BuildContext context) {
    final pc = Palette.pathogen(g.type);
    final last = g.log.isEmpty ? null : g.log.first;
    final ticker = Text.rich(
      TextSpan(style: body(15, color: AppColors.mut), children: [
        if (last != null) TextSpan(text: 'Día ${last.day} · ', style: body(15, color: pc, weight: 600)),
        TextSpan(text: last?.text ?? 'Toca un órgano marcado para elegir por dónde entras.'),
      ]),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final evolve = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: pc,
        foregroundColor: AppColors.bg,
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: g.phase == Phase.play ? onEvolve : null,
      icon: const Icon(Icons.biotech_rounded),
      label: Text('Evolucionar · ${g.pts}', style: body(16, weight: 700, color: g.phase == Phase.play ? AppColors.bg : AppColors.mut)),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: const BoxDecoration(color: AppColors.panel, border: Border(top: BorderSide(color: AppColors.line))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (!wide) ...[
          Row(children: [
            Expanded(child: StatBar('Infección', g.infection, pc, compact: true)),
            const SizedBox(width: 12),
            Expanded(child: StatBar('Vida', g.hp / 100, AppColors.red, compact: true)),
            const SizedBox(width: 12),
            Expanded(child: StatBar('Cura', g.cure, AppColors.cure, compact: true)),
          ]),
          const SizedBox(height: 8),
        ],
        if (wide)
          Row(children: [Expanded(child: ticker), const SizedBox(width: 10), evolve])
        else ...[
          SizedBox(width: double.infinity, child: ticker),
          const SizedBox(height: 8),
          Row(children: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50), side: const BorderSide(color: AppColors.line), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: onStatus,
              child: Text('Estado', style: body(15, weight: 600)),
            ),
            const SizedBox(width: 8),
            Expanded(child: evolve),
          ]),
        ],
      ]),
    );
  }
}

class _ToastView extends StatelessWidget {
  const _ToastView({required this.g, required this.frame});
  final Game g;
  final Listenable frame;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: frame,
        builder: (_, _) {
          final t = g.toast;
          final on = t != null && g.clock - t.at < 4.2;
          final col = t?.meme == true ? AppColors.cure : Palette.pathogen(g.type);
          return IgnorePointer(
            child: AnimatedOpacity(
              opacity: on ? 1 : 0,
              duration: const Duration(milliseconds: 280),
              child: AnimatedSlide(
                offset: on ? Offset.zero : const Offset(0, -.2),
                duration: const Duration(milliseconds: 280),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 460),
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    decoration: BoxDecoration(
                      color: AppColors.panel.withValues(alpha: .94),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: col.withValues(alpha: .7)),
                      boxShadow: [BoxShadow(color: col.withValues(alpha: .2), blurRadius: 24)],
                    ),
                    child: t == null
                        ? const SizedBox.shrink()
                        : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                            Text(t.title, style: display(16, weight: 700, color: t.meme ? AppColors.cure : AppColors.ink)),
                            if (t.sub.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(t.sub, style: body(14, color: AppColors.mut)),
                            ],
                          ]),
                  ),
                ),
              ),
            ),
          );
        },
      );
}
