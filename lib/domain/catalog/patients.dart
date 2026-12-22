/// Pacientes: dificultad y tipo de cuerpo.
library;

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

/// Tipos de cuerpo que el jugador puede elegir (el niño va ligado a la dificultad fácil).
const Map<String, String> bodyTypes = {'neutra': 'Neutra', 'hombre': 'Masculina', 'mujer': 'Femenina'};

/// Cuerpo infantil, reservado a la dificultad fácil.
const String childBody = 'nino';

/// Cuerpo que corresponde a una dificultad y a la elección del jugador.
String resolveBody(String difficulty, String chosen) =>
    difficulty == 'easy' ? childBody : (bodyTypes.containsKey(chosen) ? chosen : 'neutra');
