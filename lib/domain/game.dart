import 'dart:math';

import 'catalog/catalog.dart';
import 'models.dart';
import 'observable.dart';

export 'catalog/catalog.dart';
export 'models.dart';
export 'observable.dart';

/// Motor de la partida: reglas puras, sin dependencias de interfaz ni de guardado.
class Game with Observable {
  Game({required this.type, required this.name, required this.diff, String body = 'neutra', Random? rng})
      : rng = rng ?? Random(),
        body = resolveBody(diff, body),
        pts = pathogens[type]!.points {
    for (final k in organOrder) {
      org[k] = OrganState();
    }
    recompute();
  }

  final Random rng;
  final String type, name, diff;
  /// Tipo de cuerpo del paciente (ver [bodyTypes] y [childBody]).
  final String body;
  Phase phase = Phase.entry;
  int t = 0;
  int pts;
  final List<String> own = [];
  int bought = 0;
  final Map<String, OrganState> org = {};
  double alert = 0, susp = 0, cure = 0, hp = 100;
  bool curing = false, treat = false, sealed = false, hosp = false, icu = false;
  final Set<String> flags = {};
  final List<LogEntry> log = [];
  int speed = 0;
  String? sel;
  String? end; // 'win' | 'lose'
  int lastRebound = -999;

  // Estado efímero (no se guarda).
  double clock = 0;
  Toast? toast;
  final List<Particle> particles = [];
  final List<Bubble> bubbles = [];
  late Fx x;

  PathogenType get ty => pathogens[type]!;
  Difficulty get df => difficulties[diff]!;
  int get day => t ~/ 24 + 1;
  int get hour => t % 24;
  double get temp => 37 + 3 * clamp01((alert - .4) / .6);
  double get visibility => x.v * (1 - min(.8, x.lat));
  double get infection => organOrder.fold(0.0, (a, k) => a + org[k]!.i) / organOrder.length;
  double get weightedDead => organOrder.fold(0.0, (a, k) => a + organs[k]!.weight * org[k]!.d);
  int get reached => organOrder.where((k) => org[k]!.e).length;
  int cost(Trait t) => t.cost + bought ~/ 4;
  bool reqOk(Trait t) => t.req.every(own.contains);
  bool owns(String id) => own.contains(id);

  void recompute() {
    final f = Fx();
    for (final k in routes.keys) {
      f.r[k] = (ty.routes[k] ?? 0).toDouble();
    }
    f.ac = ty.acid;
    f.he = ty.heat;
    f.ev = ty.evade;
    f.lat = ty.latency;
    for (final id in own) {
      final e = traitById[id]!.eff;
      e.r.forEach((k, v) => f.r[k] = (f.r[k] ?? 0) + v);
      e.rb.forEach((k, v) => f.rb[k] = (f.rb[k] ?? 0) + v);
      e.od.forEach((k, v) => f.od[k] = (f.od[k] ?? 0) + v);
      f.v += e.v;
      f.dm += e.dm;
      f.sp += e.sp;
      f.ac += e.ac;
      f.he += e.he;
      f.ev += e.ev;
      f.dr += e.dr;
      f.bbb += e.bbb;
      f.lat += e.lat;
      f.pm += e.pm;
      f.st += e.st;
    }
    x = f;
  }

  void addLog(String text, {bool big = false, String sub = '', bool meme = false}) {
    log.insert(0, LogEntry(day, text));
    if (log.length > 80) log.removeLast();
    if (big) toast = Toast(text, sub, meme, clock);
  }

  bool flag(String k) => flags.add(k);

  /// Factor de entrada al cerebro según la ruta (0 = bloqueada).
  double brainFactor(String route) {
    if (route == 'sangre') {
      if (x.bbb < 1 || (sealed && x.bbb < 2)) return 0;
      return sealed ? .6 : .5;
    }
    if (route == 'nervio') return sealed ? .25 : .4;
    return 1;
  }

  void _rebound() {
    if (t - lastRebound < 60) return;
    lastRebound = t;
    const m = [
      'Tu patógeno llega al cerebro por la sangre y la barrera hematoencefálica le cierra la puerta en las narices.',
      'Intento de entrar en el cerebro: denegado. Como siempre.',
      'El cerebro sigue cerrado. Ni con cita previa.',
      'Rebotas contra la barrera hematoencefálica. Otra vez.',
    ];
    addLog(m[rng.nextInt(m.length)], big: sealed, meme: true);
  }

  void _seal() {
    sealed = true;
    addLog('El cerebro ha sellado la barrera hematoencefálica',
        big: true,
        meme: true,
        sub: 'Ha bastado un síntoma. Ahora solo entra quien tenga Caballo de Troya, o por los nervios.');
  }

  void _newInfection(String b, String a, String route) {
    final o = org[b]!;
    o.i = max(o.i, .004);
    particles.add(Particle(a, b, route, clock));
    if (!o.e) {
      o.e = true;
      pts += 2;
      _spawnBubble(b, 3);
      if (b == 'cer') {
        addLog('¡Has entrado en el cerebro!', big: true, sub: 'Los neurólogos no se lo creen.');
      } else {
        addLog('${organs[b]!.name}: infectado por ${routes[route]!.name.toLowerCase()}');
      }
    }
  }

  void _spawnBubble(String k, int v) {
    if (bubbles.length > 6) return;
    bubbles.add(Bubble(k, rng.nextDouble() * 2 - 1, rng.nextDouble() * 2 - 1, v, clock));
  }

  void begin(String k) {
    phase = Phase.play;
    final o = org[k]!;
    o.i = .01;
    o.e = true;
    addLog('$name entra ${entries[k]} (${organs[k]!.name.toLowerCase()}). El paciente no se entera de nada.',
        big: true, sub: 'Toca las burbujas para conseguir ADN y gástalo en Evolución.');
    speed = 1;
    notifyListeners();
  }

  /// Avanza una hora de juego.
  void tick() {
    if (phase != Phase.play) return;
    t++;
    final f = x;
    final fev = clamp01((alert - .4) / .6);
    for (final k in organOrder) {
      final o = org[k]!;
      if (o.i <= 0) continue;
      final od = organs[k]!;
      final acidM = 1 - od.acid * (1 - min(1.0, f.ac)) * .92;
      final fevM = 1 - .4 * fev * (1 - min(1.0, f.he));
      final g = .034 * ty.growth * (ty.aff[k] ?? 1) * acidM * fevM * (1 + f.sp);
      final kill = .02 * alert * od.imm * df.imm * (1 - min(.85, f.ev)) * (f.st > 0 ? 1.35 : 1) * o.i;
      final tk = treat ? .045 * max(.08, 1 - .3 * f.dr) * o.i : 0.0;
      o.i = (o.i + g * o.i * max(0.0, 1 - o.i - o.d) - kill - tk).clamp(0.0, 1 - o.d);
      o.d = min(1.0, o.d + (f.dm + (f.od[k] ?? 0)) * .0032 * o.i);
      o.i = min(o.i, 1 - o.d);
      if (o.i < 1e-4) {
        o.i = 0;
        addLog(o.d < .95
            ? 'Las defensas han limpiado ${od.name.toLowerCase()}'
            : '${od.name}: destruido por completo');
      }
    }
    for (final (a, b, route) in edges) {
      final lv = f.r[route] ?? 0;
      if (lv <= 0) continue;
      for (final (src, dst) in [(a, b), (b, a)]) {
        final s = org[src]!, d = org[dst]!;
        if (s.i < .02 || d.d > .95) continue;
        var p = s.i * .018 * lv * (1 + (f.rb[route] ?? 0)) * (ty.aff[dst] ?? 1);
        var bf = 1.0;
        if (dst == 'cer') {
          bf = brainFactor(route);
          if (bf == 0) {
            if (rng.nextDouble() < p * .3) _rebound();
            continue;
          }
          p *= bf;
        }
        if (d.i == 0) {
          if (rng.nextDouble() < p) _newInfection(dst, src, route);
        } else {
          d.i = min(1 - d.d, d.i + s.i * .0006 * lv * bf);
          if (rng.nextDouble() < .012) particles.add(Particle(src, dst, route, clock));
        }
      }
    }
    final inf = infection, vis = visibility;
    final target = clamp01(inf * 1.7 + vis * .035 * min(1.0, inf * 6)) * (1 - .3 * min(1.0, f.ev)) +
        (f.st > 0 ? .2 : 0) +
        (treat ? .3 : 0);
    alert += (clamp01(target) - alert) * .03;
    susp += vis * inf * .01 + (alert > .55 ? .003 : 0);
    if (!sealed && (vis >= df.seal || susp > .3)) _seal();
    if (vis > 0 && inf > .03 && flag('raro')) addLog('El paciente se nota raro, pero lo achaca al estrés.');
    if (temp >= 38 && flag('fiebre')) {
      addLog('Fiebre de 38 °C. El paciente se toma un paracetamol y sigue con su vida.');
    }
    if (!curing && susp >= 1) {
      curing = true;
      addLog('El paciente pide cita con su médico de cabecera',
          big: true, sub: 'Empieza la búsqueda del tratamiento.');
    }
    if (curing && !treat) {
      cure += .00085 * (.6 + vis * .06 + inf) * df.cure * ty.cure * (1 - .2 * min(3.0, f.dr)) * (icu ? 1.4 : 1);
      final ms = [
        (.15, 'Analítica: leucocitos y proteína C reactiva por las nubes.'),
        (.35, 'Pruebas de laboratorio: identifican a $name.'),
        (.6, 'Empieza el tratamiento empírico con ${ty.drug}.'),
        (.85, 'Ajustan dosis y combinación según las pruebas de sensibilidad.'),
      ];
      for (final (v, m) in ms) {
        if (cure >= v && flag('c$v')) addLog(m);
      }
      if (cure >= 1) {
        cure = 1;
        treat = true;
        addLog('Tratamiento definitivo: ${ty.drug} a pleno rendimiento',
            big: true, sub: 'Tu patógeno empieza a caer en todos los órganos.');
      }
    }
    hp = max(0, 100 * (1 - weightedDead / 85));
    if (hp < 75 && !hosp) {
      hosp = true;
      addLog('Ingreso hospitalario', big: true, sub: 'El paciente ya no puede ocultarlo.');
      if (!curing) {
        curing = true;
        susp = 1;
      }
    }
    if (hp < 45 && !icu) {
      icu = true;
      addLog('Ingreso en la UCI', big: true, sub: 'Respirador, diálisis y ECMO compran tiempo. Los médicos aceleran.');
    }
    if (t % 24 == 0) {
      pts += ((2 + inf * 5) * f.pm).round();
      if (ty.mutates && rng.nextDouble() < .08) {
        final c = traits.where((t) => t.tab == 's' && !owns(t.id) && reqOk(t) && t.cost <= 6).toList();
        if (c.isNotEmpty) {
          final tr = c[rng.nextInt(c.length)];
          own.add(tr.id);
          recompute();
          addLog('Mutación espontánea: ${tr.name}', big: true, sub: 'Los virus mutan sin pedir permiso.');
        }
      }
    }
    final infected = organOrder.where((k) => org[k]!.i > .01).toList();
    if (infected.isNotEmpty && rng.nextDouble() < .004 * infected.length) {
      _spawnBubble(infected[rng.nextInt(infected.length)], 1 + (inf * 3).round());
    }
    if (weightedDead >= 85) {
      _finish('win');
    } else if (organOrder.every((k) => org[k]!.i == 0)) {
      _finish('lose');
    }
  }

  void _finish(String r) {
    end = r;
    phase = Phase.end;
    speed = 0;
  }

  bool buy(Trait t) {
    final c = cost(t);
    if (owns(t.id) || !reqOk(t) || pts < c) return false;
    pts -= c;
    own.add(t.id);
    bought++;
    recompute();
    if (t.eff.cr > 0 && curing && !treat) {
      cure = max(0, cure - t.eff.cr);
      addLog('Los médicos tienen que replantearse el tratamiento.');
    }
    addLog('Evoluciona: ${t.name}');
    notifyListeners();
    return true;
  }

  List<Trait> dependents(Trait t) => traits.where((x) => owns(x.id) && x.req.contains(t.id)).toList();

  bool devolve(Trait t) {
    if (pts < 2 || !owns(t.id) || dependents(t).isNotEmpty) return false;
    pts -= 2;
    own.remove(t.id);
    recompute();
    addLog('Revierte: ${t.name}');
    notifyListeners();
    return true;
  }

  void collect(Bubble b) {
    if (phase != Phase.play) return;
    bubbles.remove(b);
    pts += b.value;
    notifyListeners();
  }

  /// Limpia partículas y burbujas caducadas.
  void prune() {
    particles.removeWhere((p) => clock - p.born > 1.0);
    if (particles.length > 40) particles.removeRange(0, particles.length - 40);
    bubbles.removeWhere((b) => clock - b.born > 7);
  }

  void setSpeed(int s) {
    if (phase != Phase.play) return;
    speed = s;
    notifyListeners();
  }

  void select(String? k) {
    sel = k;
    notifyListeners();
  }

  void refresh() => notifyListeners();
}
