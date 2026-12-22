/// Órganos del cuerpo: peso en el organismo, defensa local y datos reales.
library;

class OrganDef {
  final String name;
  final int weight; // % del organismo para el colapso
  final double imm; // fuerza inmune local
  final double acid; // 0..1 acidez del entorno
  final String env;
  final String fact;
  const OrganDef(this.name, this.weight, this.imm, this.env, this.fact, {this.acid = 0});
}

const Map<String, OrganDef> organs = {
  'cer': OrganDef('Cerebro', 16, .35,
      'Privilegio inmune: casi no hay defensas dentro, pero entrar es lo difícil.',
      'Sus capilares tienen las células selladas entre sí (barrera hematoencefálica): casi nada pasa de la sangre al cerebro. Solo unos pocos lo consiguen, como el meningococo, el criptococo o la rabia, que llega por los nervios.'),
  'gar': OrganDef('Garganta', 3, .9,
      'Mucosa con cilios que barren lo que entra; las amígdalas vigilan.',
      'Nariz, faringe y laringe. El moco atrapa partículas y los cilios lo empujan hacia fuera unos milímetros por minuto.'),
  'pul': OrganDef('Pulmones', 12, .9,
      'Unos 70 m² de superficie en contacto con el aire.',
      'Tienen unos 300 a 500 millones de alvéolos. Los macrófagos alveolares patrullan cada uno de ellos.'),
  'cor': OrganDef('Corazón', 11, .6,
      'Centro de la red sanguínea: todo lo que viaja en sangre pasa por aquí.',
      'Bombea unos 5 litros de sangre por minuto. Si su revestimiento interno se infecta se llama endocarditis.'),
  'hig': OrganDef('Hígado', 8, 1,
      'Filtro de la sangre que viene del intestino.',
      'Recibe por la vena porta toda la sangre del intestino. Sus macrófagos (células de Kupffer) capturan bacterias al paso. Los virus de la hepatitis lo adoran.'),
  'est': OrganDef('Estómago', 5, .5,
      'Ácido: pH entre 1,5 y 3,5. Sin resistencia al ácido casi no creces.',
      'El ácido mata casi todo lo que tragas. Helicobacter pylori sobrevive fabricando amoníaco con una enzima, la ureasa, para neutralizarlo.',
      acid: 1),
  'baz': OrganDef('Bazo', 3, 1.6,
      'Cuartel del sistema inmune: defensas altísimas.',
      'Filtra la sangre y almacena linfocitos y macrófagos. Meterse aquí es meterse en la boca del lobo.'),
  'pan': OrganDef('Páncreas', 5, .6,
      'Glándula escondida detrás del estómago.',
      'Fabrica enzimas digestivas e insulina. Virus como el de las paperas pueden inflamarlo (pancreatitis).'),
  'rin': OrganDef('Riñones', 8, .8,
      'Filtran la sangre y fabrican orina.',
      'Filtran unos 180 litros de sangre al día. Una infección de orina que sube hasta aquí se llama pielonefritis.'),
  'int': OrganDef('Intestinos', 7, 1.1,
      'Billones de bacterias propias compiten contigo por el sitio.',
      'Alberga unos 38 billones de bacterias (microbiota) y alrededor del 70 % del tejido inmune del cuerpo.'),
  'vej': OrganDef('Vejiga', 3, .7,
      'La orina suele ser estéril y arrastra todo al vaciarse.',
      'E. coli sube por la uretra con facilidad: la cistitis es una de las infecciones bacterianas más comunes.',
      acid: .15),
  'med': OrganDef('Médula espinal', 6, .4,
      'Autopista nerviosa que llega directa al cerebro.',
      'Médula espinal y nervios. La rabia viaja por dentro de los axones unos centímetros al día hasta llegar al cerebro.'),
  'pie': OrganDef('Piel', 4, .8,
      'Seca y algo ácida (pH cercano a 5): sin una herida cuesta entrar.',
      'Es el órgano más grande: casi 2 m². Su capa externa son células muertas que se renuevan cada pocas semanas.',
      acid: .25),
  'mus': OrganDef('Músculos', 4, .6,
      'Muy irrigados pero rara vez infectados.',
      'Son cerca del 40 % del peso corporal. Algunos parásitos, como la triquina, se enquistan en ellos.'),
  'hue': OrganDef('Huesos', 5, .9,
      'La médula ósea fabrica las células de la sangre.',
      'La médula ósea produce cientos de miles de millones de células sanguíneas al día. La infección del hueso (osteomielitis) es difícil de tratar porque llegan pocos fármacos.'),
};

const List<String> organOrder = [
  'cer', 'gar', 'pul', 'cor', 'hig', 'est', 'baz', 'pan', 'rin', 'int', 'vej', 'med', 'pie', 'mus', 'hue'
];

/// Órganos por los que puede entrar el patógeno, con su descripción.
const Map<String, String> entries = {
  'gar': 'al respirar', 'pul': 'inhalado hasta el fondo', 'pie': 'por una herida',
  'est': 'en un bocado', 'int': 'en agua contaminada', 'vej': 'por la uretra',
};
