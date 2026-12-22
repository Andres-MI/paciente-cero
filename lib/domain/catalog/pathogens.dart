/// Tipos de patógeno y sus estadísticas.
library;

class PathogenType {
  final String name;
  final double growth;
  final Map<String, int> routes;
  final int points;
  final double cure;
  final String drug;
  final bool mutates;
  final double acid, heat, evade, latency;
  final Map<String, double> aff;
  final List<int> stats; // contagio, resistencia, sigilo (1..5)
  final String desc;
  const PathogenType({
    required this.name, required this.growth, required this.routes,
    required this.points, required this.cure, required this.drug, this.mutates = false,
    this.acid = 0, this.heat = 0, this.evade = 0, this.latency = 0,
    required this.aff, required this.stats, required this.desc,
  });
}

const Map<String, PathogenType> pathogens = {
  'virus': PathogenType(
      name: 'Virus', growth: 1.15, routes: {'aire': 1}, points: 6, cure: .9,
      drug: 'antivirales', mutates: true,
      aff: {'gar': 1.3, 'pul': 1.3, 'hig': 1.25, 'est': .8, 'pie': .8}, stats: [5, 2, 3],
      desc: 'Se replica dentro de tus células y muta por su cuenta. Hay pocos antivirales, así que los médicos tardan más.'),
  'bacteria': PathogenType(
      name: 'Bacteria', growth: 1, routes: {'tejido': 1}, points: 8, cure: 1.2,
      drug: 'antibióticos', acid: .25,
      aff: {'gar': 1.2, 'pul': 1.2, 'vej': 1.3, 'pie': 1.2, 'int': 1.1, 'cer': .8}, stats: [3, 4, 2],
      desc: 'Robusta y versátil. Los antibióticos funcionan muy bien contra ella: necesitarás resistencias.'),
  'hongo': PathogenType(
      name: 'Hongo', growth: .78, routes: {'tejido': 1}, points: 7, cure: .8,
      drug: 'antifúngicos', heat: .3, evade: .1,
      aff: {'pie': 1.5, 'pul': 1.3, 'gar': 1.2, 'cer': .9, 'cor': .8, 'int': .9}, stats: [2, 5, 3],
      desc: 'Lento pero muy difícil de matar. Le encantan la piel y los pulmones y aguanta algo mejor la fiebre.'),
  'parasito': PathogenType(
      name: 'Parásito', growth: .85, routes: {'digest': 1}, points: 7, cure: 1.05,
      drug: 'antiparasitarios', latency: .3, evade: .15,
      aff: {'int': 1.5, 'hig': 1.3, 'mus': 1.3, 'cer': .9, 'pul': .9}, stats: [2, 3, 5],
      desc: 'Grande, sigiloso y paciente. Se mueve por el tubo digestivo como en casa y apenas da síntomas.'),
};
