import 'body_style.dart';
import 'campaign_map_style.dart';
import 'hologram_style.dart';
import 'thermal_style.dart';
import 'translucent_style.dart';
import 'xray_style.dart';

export 'body_style.dart';

/// Estilos disponibles. Para añadir uno, créalo y añádelo a [all].
abstract final class BodyStyles {
  static const List<BodyStyle> all = [
    TranslucentStyle(),
    HologramStyle(),
    XrayStyle(),
    ThermalStyle(),
    CampaignMapStyle(),
  ];

  static BodyStyle get fallback => all.first;

  static BodyStyle byId(String? id) => all.firstWhere((s) => s.id == id, orElse: () => fallback);
}
