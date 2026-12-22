import '../domain/game.dart';

/// Convierte una partida a JSON y de vuelta (versión 1 del formato).
abstract final class GameSerializer {
  static Map<String, dynamic> toJson(Game g) => {
        'v': 1, 'type': g.type, 'name': g.name, 'diff': g.diff, 'body': g.body, 'phase': g.phase.name, 't': g.t, 'pts': g.pts,
        'own': g.own, 'bought': g.bought, 'org': g.org.map((k, v) => MapEntry(k, {'i': v.i, 'd': v.d, 'e': v.e})),
        'alert': g.alert, 'susp': g.susp, 'cure': g.cure, 'hp': g.hp, 'curing': g.curing, 'treat': g.treat,
        'sealed': g.sealed, 'hosp': g.hosp, 'icu': g.icu, 'flags': g.flags.toList(),
        'log': g.log.map((e) => [e.day, e.text]).toList(), 'end': g.end, 'rb': g.lastRebound,
      };

  static Game? fromJson(Map<String, dynamic> j) {
    if (j['v'] != 1 || !pathogens.containsKey(j['type'])) return null;
    final g = Game(type: j['type'], name: j['name'], diff: j['diff'], body: j['body'] ?? j['sil'] ?? 'neutra');
    g.phase = Phase.values.byName(j['phase']);
    g.t = j['t'];
    g.pts = j['pts'];
    g.own.addAll((j['own'] as List).cast<String>().where(traitById.containsKey));
    g.bought = j['bought'];
    (j['org'] as Map).forEach((k, v) {
      if (g.org.containsKey(k)) g.org[k] = _organ((v as Map).cast<String, dynamic>());
    });
    g.alert = (j['alert'] as num).toDouble();
    g.susp = (j['susp'] as num).toDouble();
    g.cure = (j['cure'] as num).toDouble();
    g.hp = (j['hp'] as num).toDouble();
    g.curing = j['curing'];
    g.treat = j['treat'];
    g.sealed = j['sealed'];
    g.hosp = j['hosp'];
    g.icu = j['icu'];
    g.flags.addAll((j['flags'] as List).cast<String>());
    for (final e in (j['log'] as List)) {
      g.log.add(LogEntry(e[0] as int, e[1] as String));
    }
    g.end = j['end'];
    g.lastRebound = j['rb'] ?? -999;
    g.recompute();
    return g;
  }

  static OrganState _organ(Map<String, dynamic> j) => OrganState()
    ..i = (j['i'] as num).toDouble()
    ..d = (j['d'] as num).toDouble()
    ..e = j['e'] as bool;
}
