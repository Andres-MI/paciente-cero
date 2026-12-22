import 'dart:ui';

/// Datos fijos del juego: órganos, rutas, patógenos, dificultades y mejoras.

class OrganDef {
  final String name;
  final int weight; // % del organismo para el colapso
  final double imm; // fuerza inmune local
  final double acid; // 0..1 acidez del entorno
  final Color color;
  final String env;
  final String fact;
  const OrganDef(this.name, this.weight, this.imm, this.color, this.env, this.fact, {this.acid = 0});
}

const Map<String, OrganDef> organs = {
  'cer': OrganDef('Cerebro', 16, .35, Color(0xFFE89AAB),
      'Privilegio inmune: casi no hay defensas dentro, pero entrar es lo difícil.',
      'Sus capilares tienen las células selladas entre sí (barrera hematoencefálica): casi nada pasa de la sangre al cerebro. Solo unos pocos lo consiguen, como el meningococo, el criptococo o la rabia, que llega por los nervios.'),
  'gar': OrganDef('Garganta', 3, .9, Color(0xFFDE7F86),
      'Mucosa con cilios que barren lo que entra; las amígdalas vigilan.',
      'Nariz, faringe y laringe. El moco atrapa partículas y los cilios lo empujan hacia fuera unos milímetros por minuto.'),
  'pul': OrganDef('Pulmones', 12, .9, Color(0xFFE0859C),
      'Unos 70 m² de superficie en contacto con el aire.',
      'Tienen unos 300 a 500 millones de alvéolos. Los macrófagos alveolares patrullan cada uno de ellos.'),
  'cor': OrganDef('Corazón', 11, .6, Color(0xFFC4283F),
      'Centro de la red sanguínea: todo lo que viaja en sangre pasa por aquí.',
      'Bombea unos 5 litros de sangre por minuto. Si su revestimiento interno se infecta se llama endocarditis.'),
  'hig': OrganDef('Hígado', 8, 1, Color(0xFF8E3A2C),
      'Filtro de la sangre que viene del intestino.',
      'Recibe por la vena porta toda la sangre del intestino. Sus macrófagos (células de Kupffer) capturan bacterias al paso. Los virus de la hepatitis lo adoran.'),
  'est': OrganDef('Estómago', 5, .5, Color(0xFFDB9C7C),
      'Ácido: pH entre 1,5 y 3,5. Sin resistencia al ácido casi no creces.',
      'El ácido mata casi todo lo que tragas. Helicobacter pylori sobrevive fabricando amoníaco con una enzima, la ureasa, para neutralizarlo.',
      acid: 1),
  'baz': OrganDef('Bazo', 3, 1.6, Color(0xFF7A2A4B),
      'Cuartel del sistema inmune: defensas altísimas.',
      'Filtra la sangre y almacena linfocitos y macrófagos. Meterse aquí es meterse en la boca del lobo.'),
  'pan': OrganDef('Páncreas', 5, .6, Color(0xFFE2B86A),
      'Glándula escondida detrás del estómago.',
      'Fabrica enzimas digestivas e insulina. Virus como el de las paperas pueden inflamarlo (pancreatitis).'),
  'rin': OrganDef('Riñones', 8, .8, Color(0xFF9B2F46),
      'Filtran la sangre y fabrican orina.',
      'Filtran unos 180 litros de sangre al día. Una infección de orina que sube hasta aquí se llama pielonefritis.'),
  'int': OrganDef('Intestinos', 7, 1.1, Color(0xFFD69384),
      'Billones de bacterias propias compiten contigo por el sitio.',
      'Alberga unos 38 billones de bacterias (microbiota) y alrededor del 70 % del tejido inmune del cuerpo.'),
  'vej': OrganDef('Vejiga', 3, .7, Color(0xFFD4AE57),
      'La orina suele ser estéril y arrastra todo al vaciarse.',
      'E. coli sube por la uretra con facilidad: la cistitis es una de las infecciones bacterianas más comunes.',
      acid: .15),
  'med': OrganDef('Médula espinal', 6, .4, Color(0xFFF0D46A),
      'Autopista nerviosa que llega directa al cerebro.',
      'Médula espinal y nervios. La rabia viaja por dentro de los axones unos centímetros al día hasta llegar al cerebro.'),
  'pie': OrganDef('Piel', 4, .8, Color(0xFFDDA88F),
      'Seca y algo ácida (pH cercano a 5): sin una herida cuesta entrar.',
      'Es el órgano más grande: casi 2 m². Su capa externa son células muertas que se renuevan cada pocas semanas.',
      acid: .25),
  'mus': OrganDef('Músculos', 4, .6, Color(0xFFB8425A),
      'Muy irrigados pero rara vez infectados.',
      'Son cerca del 40 % del peso corporal. Algunos parásitos, como la triquina, se enquistan en ellos.'),
  'hue': OrganDef('Huesos', 5, .9, Color(0xFFE9DFCB),
      'La médula ósea fabrica las células de la sangre.',
      'La médula ósea produce cientos de miles de millones de células sanguíneas al día. La infección del hueso (osteomielitis) es difícil de tratar porque llegan pocos fármacos.'),
};

const List<String> organOrder = [
  'cer', 'gar', 'pul', 'cor', 'hig', 'est', 'baz', 'pan', 'rin', 'int', 'vej', 'med', 'pie', 'mus', 'hue'
];

/// Punto de referencia de cada órgano (coordenadas del cuerpo, 400 x 780).
const Map<String, Offset> anchor = {
  'cer': Offset(200, 62), 'gar': Offset(200, 150), 'pul': Offset(158, 270), 'cor': Offset(214, 300),
  'hig': Offset(168, 366), 'est': Offset(252, 382), 'baz': Offset(290, 360), 'pan': Offset(232, 414),
  'rin': Offset(150, 432), 'int': Offset(200, 486), 'vej': Offset(200, 553), 'med': Offset(200, 240),
  'pie': Offset(272, 520), 'mus': Offset(76, 300), 'hue': Offset(152, 692),
};

/// Etiquetas laterales: órgano, lado (true = izquierda), y.
const List<(String, bool, double)> labels = [
  ('cer', true, 58), ('gar', true, 140), ('pul', true, 250), ('hig', true, 350), ('rin', true, 430),
  ('mus', true, 470), ('hue', true, 680), ('med', false, 200), ('cor', false, 290), ('baz', false, 340),
  ('est', false, 385), ('pan', false, 430), ('int', false, 482), ('vej', false, 548), ('pie', false, 612),
];

const Map<String, String> entries = {
  'gar': 'al respirar', 'pul': 'inhalado hasta el fondo', 'pie': 'por una herida',
  'est': 'en un bocado', 'int': 'en agua contaminada', 'vej': 'por la uretra',
};

class RouteDef {
  final String name;
  final Color color;
  final String need;
  const RouteDef(this.name, this.color, this.need);
}

const Map<String, RouteDef> routes = {
  'aire': RouteDef('Vía aérea', Color(0xFF8FD0FF), 'Aerosoles'),
  'digest': RouteDef('Vía digestiva', Color(0xFFE9B86A), 'Tránsito digestivo'),
  'sangre': RouteDef('Sangre', Color(0xFFFF4357), 'Invasión sanguínea'),
  'linfa': RouteDef('Linfa', Color(0xFF7FF0C4), 'Vía linfática'),
  'nervio': RouteDef('Nervios', Color(0xFFFFF06A), 'Tropismo nervioso'),
  'orina': RouteDef('Vía urinaria', Color(0xFFE0A23C), 'Ascenso urinario'),
  'tejido': RouteDef('Contacto entre tejidos', Color(0xFFFF9C80), 'Invasión tisular'),
};

const List<(String, String, String)> edges = [
  ('gar', 'pul', 'aire'), ('gar', 'est', 'digest'), ('est', 'int', 'digest'), ('int', 'hig', 'digest'),
  ('est', 'pan', 'digest'), ('hig', 'pan', 'digest'),
  ('cor', 'pul', 'sangre'), ('cor', 'cer', 'sangre'), ('cor', 'hig', 'sangre'), ('cor', 'rin', 'sangre'),
  ('cor', 'baz', 'sangre'), ('cor', 'mus', 'sangre'), ('cor', 'hue', 'sangre'), ('cor', 'pie', 'sangre'),
  ('cor', 'int', 'sangre'), ('cor', 'est', 'sangre'), ('cor', 'pan', 'sangre'), ('cor', 'med', 'sangre'),
  ('gar', 'baz', 'linfa'), ('pul', 'baz', 'linfa'), ('int', 'baz', 'linfa'), ('pie', 'baz', 'linfa'),
  ('mus', 'baz', 'linfa'), ('baz', 'cor', 'linfa'),
  ('pie', 'med', 'nervio'), ('mus', 'med', 'nervio'), ('med', 'cer', 'nervio'), ('gar', 'cer', 'nervio'),
  ('rin', 'vej', 'orina'), ('pie', 'mus', 'tejido'), ('mus', 'hue', 'tejido'), ('vej', 'pie', 'tejido'),
];

class PathogenType {
  final String name;
  final Color color;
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
    required this.name, required this.color, required this.growth, required this.routes,
    required this.points, required this.cure, required this.drug, this.mutates = false,
    this.acid = 0, this.heat = 0, this.evade = 0, this.latency = 0,
    required this.aff, required this.stats, required this.desc,
  });
}

const Map<String, PathogenType> pathogens = {
  'virus': PathogenType(
      name: 'Virus', color: Color(0xFFC6FF3D), growth: 1.15, routes: {'aire': 1}, points: 6, cure: .9,
      drug: 'antivirales', mutates: true,
      aff: {'gar': 1.3, 'pul': 1.3, 'hig': 1.25, 'est': .8, 'pie': .8}, stats: [5, 2, 3],
      desc: 'Se replica dentro de tus células y muta por su cuenta. Hay pocos antivirales, así que los médicos tardan más.'),
  'bacteria': PathogenType(
      name: 'Bacteria', color: Color(0xFF4EE6FF), growth: 1, routes: {'tejido': 1}, points: 8, cure: 1.2,
      drug: 'antibióticos', acid: .25,
      aff: {'gar': 1.2, 'pul': 1.2, 'vej': 1.3, 'pie': 1.2, 'int': 1.1, 'cer': .8}, stats: [3, 4, 2],
      desc: 'Robusta y versátil. Los antibióticos funcionan muy bien contra ella: necesitarás resistencias.'),
  'hongo': PathogenType(
      name: 'Hongo', color: Color(0xFFFFB23E), growth: .78, routes: {'tejido': 1}, points: 7, cure: .8,
      drug: 'antifúngicos', heat: .3, evade: .1,
      aff: {'pie': 1.5, 'pul': 1.3, 'gar': 1.2, 'cer': .9, 'cor': .8, 'int': .9}, stats: [2, 5, 3],
      desc: 'Lento pero muy difícil de matar. Le encantan la piel y los pulmones y aguanta algo mejor la fiebre.'),
  'parasito': PathogenType(
      name: 'Parásito', color: Color(0xFFFF5FA8), growth: .85, routes: {'digest': 1}, points: 7, cure: 1.05,
      drug: 'antiparasitarios', latency: .3, evade: .15,
      aff: {'int': 1.5, 'hig': 1.3, 'mus': 1.3, 'cer': .9, 'pul': .9}, stats: [2, 3, 5],
      desc: 'Grande, sigiloso y paciente. Se mueve por el tubo digestivo como en casa y apenas da síntomas.'),
};

class Difficulty {
  final String name;
  final double imm, cure, seal;
  final String desc;
  const Difficulty(this.name, this.imm, this.cure, this.seal, this.desc);
}

const Map<String, Difficulty> difficulties = {
  'easy': Difficulty('Niño', .75, .7, 3, 'Un niño de 8 años: defensas todavía inmaduras y síntomas que se confunden con un catarro. Modo fácil.'),
  'norm': Difficulty('Adulto', 1, 1, 2, 'Un adulto sano de 40 años. Modo normal.'),
  'hard': Difficulty('Deportista', 1.3, 1.3, 1,
      'Defensas de hierro y revisiones médicas frecuentes. El cerebro se sella con un solo síntoma.'),
};

/// Efectos de una mejora.
class Eff {
  final Map<String, double> r, rb, od;
  final double v, dm, sp, ac, he, ev, dr, bbb, lat, pm, st, cr;
  const Eff({
    this.r = const {}, this.rb = const {}, this.od = const {}, this.v = 0, this.dm = 0, this.sp = 0,
    this.ac = 0, this.he = 0, this.ev = 0, this.dr = 0, this.bbb = 0, this.lat = 0, this.pm = 0,
    this.st = 0, this.cr = 0,
  });
}

class Trait {
  final String id, tab, name;
  final int cost;
  final List<String> req;
  final Eff eff;
  final String desc, fact;
  const Trait(this.id, this.tab, this.name, this.cost, this.req, this.eff, this.desc, this.fact);
}

const Map<String, String> tabs = {'t': 'Transmisión', 's': 'Síntomas', 'h': 'Habilidades'};

const List<Trait> traits = [
  Trait('t_air1', 't', 'Aerosoles', 6, [], Eff(r: {'aire': 1}),
      'Partículas diminutas que bajan de la garganta a los pulmones con cada respiración.',
      'Las gotas de menos de 5 micras llegan hasta los alvéolos; las grandes se quedan en la nariz.'),
  Trait('t_air2', 't', 'Afinidad alveolar', 10, ['t_air1'], Eff(r: {'aire': 1}),
      'Se une a receptores de las células del alvéolo.',
      'El SARS-CoV-2 entra en las células por el receptor ACE2, muy abundante en el pulmón.'),
  Trait('t_dig1', 't', 'Tránsito digestivo', 6, [], Eff(r: {'digest': 1}),
      'Viaja con la comida de la garganta al estómago, al intestino y al hígado.',
      'La vía fecal-oral es la de norovirus, cólera o salmonela.'),
  Trait('t_dig2', 't', 'Adhesinas intestinales', 10, ['t_dig1'], Eff(r: {'digest': 1}),
      'Se agarra a la pared del tubo digestivo en vez de ser arrastrado.',
      'E. coli usa fimbrias, pelos microscópicos, para no irse con la corriente.'),
  Trait('t_bl1', 't', 'Invasión sanguínea', 9, [], Eff(r: {'sangre': 1}),
      'Pasa a la sangre y llega al corazón, que lo reparte por todo el cuerpo.',
      'Bacterias en sangre se llama bacteriemia; virus en sangre, viremia.'),
  Trait('t_bl2', 't', 'Diseminación hematógena', 14, ['t_bl1'], Eff(r: {'sangre': 1}),
      'Sobrevive más tiempo en la sangre y se asienta en más órganos.',
      'El meningococo puede pasar de la garganta a la sangre y causar una sepsis en cuestión de horas.'),
  Trait('t_ly1', 't', 'Vía linfática', 6, [], Eff(r: {'linfa': 1}),
      'Viaja por los vasos linfáticos hacia los ganglios y el bazo.',
      'La linfa drena a los ganglios: por eso se hinchan cuando tienes una infección.'),
  Trait('t_ly2', 't', 'Escape ganglionar', 10, ['t_ly1'], Eff(r: {'linfa': 1}),
      'Sobrevive dentro de los macrófagos que debían destruirlo.',
      'La bacteria de la peste (Yersinia pestis) hincha tanto los ganglios que forma los famosos bubones.'),
  Trait('t_ne1', 't', 'Tropismo nervioso', 10, [], Eff(r: {'nervio': 1}),
      'Entra en las terminaciones nerviosas y viaja por dentro de los axones.',
      'La rabia sube por los nervios unos centímetros al día hasta el cerebro.'),
  Trait('t_ne2', 't', 'Transporte axonal rápido', 15, ['t_ne1'], Eff(r: {'nervio': 1}),
      'Secuestra los motores de la neurona para viajar más rápido.',
      'El virus del herpes usa la dineína, la proteína que transporta cargas hacia el centro de la neurona.'),
  Trait('t_ur', 't', 'Ascenso urinario', 5, [], Eff(r: {'orina': 1}),
      'Sube por los uréteres de la vejiga a los riñones, y baja de vuelta.',
      'Una cistitis que sube al riñón se convierte en pielonefritis.'),
  Trait('t_ti1', 't', 'Invasión tisular', 5, [], Eff(r: {'tejido': 1}),
      'Se abre paso entre tejidos vecinos: piel, músculo, hueso.',
      'Algunas bacterias fabrican hialuronidasa, una enzima que disuelve el pegamento entre células.'),
  Trait('t_ti2', 't', 'Enzimas destructoras', 9, ['t_ti1'], Eff(r: {'tejido': 1}),
      'Disuelve las barreras entre tejidos mucho más rápido.',
      'El estreptococo del grupo A puede causar fascitis necrotizante, que avanza varios centímetros por hora.'),
  Trait('s_fat', 's', 'Fatiga', 2, [], Eff(v: .4, sp: .05),
      'El paciente está cansado. Nadie sospecha nada.',
      'El cansancio de una infección lo provocan las citoquinas, los mensajeros del sistema inmune.'),
  Trait('s_tos', 's', 'Tos', 3, [], Eff(v: 1, rb: {'aire': .6}, od: {'gar': .2, 'pul': .2}),
      'Irrita la vía aérea; las secreciones bajan hacia los pulmones.',
      'Aspirar secreciones de la garganta es la causa más típica de neumonía.'),
  Trait('s_nau', 's', 'Náuseas', 2, [], Eff(v: .6, od: {'est': .2}),
      'Malestar de estómago. Poco daño, poca atención.',
      'El centro del vómito está en el tronco del encéfalo y recibe avisos del estómago.'),
  Trait('s_dia', 's', 'Diarrea', 5, ['s_nau'], Eff(v: 1.2, rb: {'digest': .6}, od: {'int': .8}),
      'El intestino se vacía a toda prisa y te arrastra por el tubo digestivo.',
      'La toxina del cólera hace que el intestino expulse agua: hasta 20 litros al día.'),
  Trait('s_eru', 's', 'Erupción cutánea', 4, [], Eff(v: 1.2, rb: {'tejido': .5}, od: {'pie': .8}),
      'Manchas en la piel. Se ven a simple vista.',
      'Las manchas del sarampión aparecen cuando el sistema inmune ataca la piel infectada.'),
  Trait('s_mia', 's', 'Mialgia', 4, ['s_fat'], Eff(v: .8, od: {'mus': 1}),
      'Dolor muscular por todo el cuerpo.',
      'En la gripe duele todo por las citoquinas, aunque el virus no esté en el músculo.'),
  Trait('s_inf', 's', 'Inflamación', 6, ['s_fat'], Eff(v: 1.2, dm: .4),
      'Daña el tejido de todos los órganos infectados.',
      'Rubor, calor, tumor y dolor: los cuatro signos de la inflamación, descritos hace 2.000 años.'),
  Trait('s_neu', 's', 'Neumonía', 10, ['s_tos', 's_inf'], Eff(v: 2, od: {'pul': 2.5}, rb: {'aire': .3}),
      'Los alvéolos se llenan de líquido.',
      'Con los alvéolos encharcados el oxígeno no pasa a la sangre.'),
  Trait('s_hep', 's', 'Hepatitis', 9, ['s_inf'], Eff(v: 1.5, od: {'hig': 2.5, 'pan': 1}),
      'Inflamación del hígado.',
      'Cuando el hígado falla se acumula bilirrubina y la piel se vuelve amarilla (ictericia).'),
  Trait('s_mio', 's', 'Miocarditis', 11, ['s_inf'], Eff(v: 1.5, od: {'cor': 3}),
      'Inflamación del músculo del corazón.',
      'Virus como el Coxsackie pueden inflamar el corazón y causar arritmias.'),
  Trait('s_nef', 's', 'Nefritis', 10, ['s_inf'], Eff(v: 1.5, od: {'rin': 2.5, 'vej': 1.5}),
      'Los filtros del riñón se dañan.',
      'Sin riñones la urea se acumula; en la UCI la diálisis hace su trabajo.'),
  Trait('s_men', 's', 'Meningitis', 12, ['s_inf'], Eff(v: 2.5, od: {'cer': 3, 'med': 2.5}),
      'Inflama las capas que envuelven el cerebro y la médula. Solo daña si ya estás dentro.',
      'Fiebre, dolor de cabeza y rigidez de nuca: una urgencia médica.'),
  Trait('s_ost', 's', 'Osteomielitis', 9, ['s_inf'], Eff(v: 1, od: {'hue': 3}),
      'Infección e inflamación del hueso.',
      'Al hueso llega poca sangre, por eso estas infecciones necesitan semanas de tratamiento.'),
  Trait('s_nec', 's', 'Necrosis', 14, ['s_inf'], Eff(v: 2, dm: 1.2),
      'Las células infectadas mueren en masa.',
      'La gangrena es necrosis a gran escala: el tejido muerto se vuelve negro.'),
  Trait('s_sep', 's', 'Sepsis', 18, ['s_nec', 't_bl1'], Eff(v: 3, dm: 1.5, rb: {'sangre': .5}),
      'La respuesta del cuerpo a la infección daña sus propios órganos.',
      'La sepsis causa alrededor de 1 de cada 5 muertes en el mundo.'),
  Trait('s_tor', 's', 'Tormenta de citoquinas', 20, ['s_sep'], Eff(v: 4, dm: 2.5, st: 1),
      'El sistema inmune se desboca y arrasa con todo, también contigo.',
      'Fue una de las causas de muerte en la gripe de 1918, sobre todo en adultos jóvenes con defensas fuertes.'),
  Trait('s_hem', 's', 'Hemorragias', 20, ['s_nec'], Eff(v: 3, dm: 1.5),
      'Los vasos sanguíneos se rompen.',
      'El ébola daña las paredes de los vasos y altera la coagulación.'),
  Trait('s_cid', 's', 'Coagulación intravascular', 24, ['s_sep', 's_hem'], Eff(v: 3, dm: 2.5),
      'Coágulos por todas partes y, a la vez, sangrados.',
      'La CID forma miles de microcoágulos y agota los factores de coagulación.'),
  Trait('h_ac1', 'h', 'Resistencia al ácido I', 5, [], Eff(ac: .5),
      'Sobrevive mejor en el estómago, la piel y la orina.',
      'Helicobacter pylori fabrica amoníaco para neutralizar el ácido a su alrededor.'),
  Trait('h_ac2', 'h', 'Resistencia al ácido II', 9, ['h_ac1'], Eff(ac: .5),
      'El ácido del estómago ya no te frena.',
      'Algunas bacterias bombean protones hacia fuera para mantener neutro su interior.'),
  Trait('h_he1', 'h', 'Termotolerancia I', 6, [], Eff(he: .5),
      'La fiebre te frena menos.',
      'Muchos patógenos se replican peor a 39-40 °C: la fiebre es un arma, no un fallo.'),
  Trait('h_he2', 'h', 'Termotolerancia II', 10, ['h_he1'], Eff(he: .5),
      'La fiebre ya no te afecta.',
      'El hongo Candida auris tolera temperaturas altas, una de las razones de su peligrosidad.'),
  Trait('h_ev1', 'h', 'Camuflaje antigénico I', 8, [], Eff(ev: .2),
      'Las defensas te reconocen peor.',
      'La gripe cambia poco a poco sus proteínas de superficie: por eso hay vacuna nueva cada año.'),
  Trait('h_ev2', 'h', 'Camuflaje antigénico II', 13, ['h_ev1'], Eff(ev: .2),
      'Cambias de disfraz antes de que te identifiquen.',
      'El tripanosoma de la enfermedad del sueño cambia su abrigo de proteínas cada pocos días.'),
  Trait('h_ev3', 'h', 'Camuflaje antigénico III', 20, ['h_ev2'], Eff(ev: .25),
      'Mutas tan rápido que los anticuerpos siempre llegan tarde.',
      'El VIH muta tanto que dentro de un solo paciente hay millones de variantes.'),
  Trait('h_dr1', 'h', 'Resistencia a fármacos I', 10, [], Eff(dr: 1, cr: .08),
      'El tratamiento funciona peor. Si ya lo están preparando, retrocede.',
      'Las betalactamasas son enzimas bacterianas que rompen la penicilina.'),
  Trait('h_dr2', 'h', 'Resistencia a fármacos II', 16, ['h_dr1'], Eff(dr: 1, cr: .1),
      'Los médicos tienen que cambiar de fármaco.',
      'Las bombas de eflujo expulsan el fármaco antes de que haga efecto.'),
  Trait('h_dr3', 'h', 'Resistencia a fármacos III', 24, ['h_dr2'], Eff(dr: 1, cr: .12),
      'Superpatógeno: casi nada te afecta.',
      'Las infecciones resistentes ya causan más de un millón de muertes al año.'),
  Trait('h_bbb1', 'h', 'Cruce de barrera hematoencefálica', 14, ['t_bl1'], Eff(bbb: 1),
      'Permite entrar al cerebro desde la sangre... mientras la barrera no se selle.',
      'El meningococo se pega a las células de los capilares cerebrales para colarse entre ellas.'),
  Trait('h_bbb2', 'h', 'Caballo de Troya', 22, ['h_bbb1'], Eff(bbb: 1),
      'Viajas escondido dentro de glóbulos blancos con pase VIP al cerebro. Funciona incluso con la barrera sellada.',
      'El hongo Cryptococcus y el VIH entran al cerebro dentro de monocitos y macrófagos.'),
  Trait('h_lat', 'h', 'Latencia', 8, [], Eff(lat: .35),
      'Te escondes y das menos señales.',
      'El virus de la varicela duerme en los nervios durante décadas y vuelve como herpes zóster.'),
  Trait('h_bio', 'h', 'Biopelícula', 10, [], Eff(ev: .1, dr: .5),
      'Una capa pegajosa te protege de defensas y fármacos.',
      'Dentro de una biopelícula las bacterias toleran hasta 1.000 veces más antibiótico.'),
  Trait('h_hm', 'h', 'Hipermutación', 8, [], Eff(pm: .3),
      'Ganas más ADN cada día.',
      'Los virus de ARN cometen alrededor de un error por cada 10.000 letras que copian.'),
];

final Map<String, Trait> traitById = {for (final t in traits) t.id: t};

/// Estilos visuales del mapa del cuerpo.
const Map<String, (String, String)> visualStyles = {
  'translucido': ('Anatomía translúcida', 'Piel de cristal y órganos con volumen sobre un escáner.'),
  'holograma': ('Holograma clínico', 'Líneas de luz cian, como un monitor médico de ciencia ficción.'),
  'rayos': ('Radiografía', 'Huesos que brillan y órganos en penumbra.'),
  'termica': ('Cámara térmica', 'La infección es calor; la fiebre tiñe todo el cuerpo.'),
  'mapa': ('Mapa de campaña', 'El cuerpo como un continente con regiones y fronteras.'),
};

/// Siluetas elegibles (la infantil va con la dificultad Niño).
const Map<String, String> silhouettes = {'neutra': 'Neutra', 'hombre': 'Masculina', 'mujer': 'Femenina'};
