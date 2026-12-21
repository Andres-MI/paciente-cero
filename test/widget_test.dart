import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paciente_cero/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('la pantalla de inicio se muestra y abre el juego', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(400, 900));
    await tester.pumpWidget(const PacienteCeroApp());
    await tester.pump();
    expect(find.text('Paciente Cero'), findsOneWidget);
    await tester.dragUntilVisible(find.text('Elegir punto de entrada'), find.byType(ListView).first, const Offset(0, -300));
    await tester.ensureVisible(find.text('Elegir punto de entrada'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.text('Elegir punto de entrada'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Evolucionar · 6'), findsOneWidget);
  });
}
