import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Comprueba que cada capa solo importa lo que le corresponde:
/// presentación → dominio ← datos.
void main() {
  Iterable<(String, String)> imports(String dir) sync* {
    for (final f in Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final m in RegExp(r"^(?:import|export) '([^']+)'", multiLine: true).allMatches(f.readAsStringSync())) {
        yield (f.path, m.group(1)!);
      }
    }
  }

  test('el dominio no depende de Flutter, de dart:ui ni de otras capas', () {
    for (final (file, uri) in imports('lib/domain')) {
      expect(uri.startsWith('package:') || uri == 'dart:ui' || uri.contains('presentation/') || uri.contains('data/'), isFalse,
          reason: '$file importa $uri');
    }
  });

  test('los datos no dependen de la presentación', () {
    for (final (file, uri) in imports('lib/data')) {
      expect(uri.contains('presentation/'), isFalse, reason: '$file importa $uri');
    }
  });

  test('la presentación no depende de la capa de datos', () {
    for (final (file, uri) in imports('lib/presentation')) {
      expect(uri.contains('/data/') || uri.startsWith('package:shared_preferences'), isFalse, reason: '$file importa $uri');
    }
  });

  test('los estilos y las capas del cuerpo no dependen de pantallas ni widgets', () {
    for (final dir in ['lib/presentation/body/styles', 'lib/presentation/body/layers', 'lib/presentation/body/geometry']) {
      for (final (file, uri) in imports(dir)) {
        expect(uri.contains('screens/') || uri.contains('widgets/') || uri.contains('state/'), isFalse, reason: '$file importa $uri');
      }
    }
  });
}
