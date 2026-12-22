/// Rutas de contagio entre órganos.
library;

class RouteDef {
  final String name;
  final String need;
  const RouteDef(this.name, this.need);
}

const Map<String, RouteDef> routes = {
  'aire': RouteDef('Vía aérea', 'Aerosoles'),
  'digest': RouteDef('Vía digestiva', 'Tránsito digestivo'),
  'sangre': RouteDef('Sangre', 'Invasión sanguínea'),
  'linfa': RouteDef('Linfa', 'Vía linfática'),
  'nervio': RouteDef('Nervios', 'Tropismo nervioso'),
  'orina': RouteDef('Vía urinaria', 'Ascenso urinario'),
  'tejido': RouteDef('Contacto entre tejidos', 'Invasión tisular'),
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
