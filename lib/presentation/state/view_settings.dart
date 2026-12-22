import 'package:material_ui/material_ui.dart';

import '../../domain/repositories.dart';
import '../body/styles/style_registry.dart';

/// Preferencias de visualización (estilo del mapa), persistidas entre sesiones.
class ViewSettings extends ChangeNotifier {
  ViewSettings(this._prefs);

  static const _styleKey = 'body_style';

  final PreferencesRepository _prefs;
  BodyStyle _style = BodyStyles.fallback;

  BodyStyle get style => _style;

  Future<void> load() async {
    _style = BodyStyles.byId(await _prefs.read(_styleKey));
    notifyListeners();
  }

  void setStyle(BodyStyle s) {
    if (s.id == _style.id) return;
    _style = s;
    notifyListeners();
    _prefs.write(_styleKey, s.id);
  }
}
