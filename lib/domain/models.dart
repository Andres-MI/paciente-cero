/// Estado y entidades de una partida.
library;

double clamp01(double x) => x < 0 ? 0 : (x > 1 ? 1 : x);

class OrganState {
  double i = 0; // fracción infectada
  double d = 0; // fracción destruida
  bool e = false; // alguna vez alcanzado
}

class LogEntry {
  final int day;
  final String text;
  const LogEntry(this.day, this.text);
}

class Toast {
  final String title, sub;
  final bool meme;
  final double at;
  const Toast(this.title, this.sub, this.meme, this.at);
}

/// Contagio en vuelo de un órgano a otro (efecto visual efímero).
class Particle {
  final String from, to, route;
  final double born;
  const Particle(this.from, this.to, this.route, this.born);
}

/// Burbuja de ADN para recoger. La posición en pantalla la decide la vista:
/// aquí solo se guarda el órgano y un desplazamiento aleatorio normalizado (-1..1).
class Bubble {
  final String organ;
  final double jx, jy;
  final int value;
  final double born;
  const Bubble(this.organ, this.jx, this.jy, this.value, this.born);
}

/// Efectos agregados del patógeno y sus mejoras.
class Fx {
  final Map<String, double> r = {}, rb = {}, od = {};
  double v = 0, dm = 0, sp = 0, ac = 0, he = 0, ev = 0, dr = 0, bbb = 0, lat = 0, pm = 1, st = 0;
}

enum Phase { entry, play, end }
