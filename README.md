# Paciente Cero

Juego de estrategia en Flutter: diriges un patógeno (virus, bacteria, hongo o parásito) que invade un cuerpo humano órgano a órgano, mientras el sistema inmune y los médicos buscan el tratamiento. Funciona en Android, iOS, web, Windows, macOS y Linux.

## Cuerpos y estilos

- Cinco estilos de mapa: anatomía translúcida, holograma clínico, radiografía, cámara térmica y mapa de campaña. Se eligen al empezar y se pueden cambiar en la partida con el botón de la paleta.
- Tres siluetas de adulto (neutra, masculina y femenina). El modo fácil, «Niño», usa siempre el cuerpo infantil.

## Ejecutar

```bash
flutter pub get
flutter run            # en el dispositivo o emulador conectado
flutter run -d chrome  # en el navegador
```

## Compilar

```bash
flutter build apk --release        # Android (APK instalable)
flutter build appbundle --release  # Android para Google Play
flutter build ipa                  # iOS (necesita macOS y Xcode)
flutter build web --release
```

Para publicar en Google Play hace falta firmar con tu propia clave: https://docs.flutter.dev/deployment/android

## Arquitectura

Tres capas. Las dependencias solo van hacia el dominio: `presentation → domain ← data`.
`test/architecture_test.dart` falla si alguien rompe esta regla.

```
lib/
  main.dart                 Punto de composición: crea los repositorios y arranca la app
  domain/                   Reglas del juego en Dart puro (sin Flutter ni dart:ui)
    catalog/                Órganos, rutas, patógenos, pacientes y mejoras
    game.dart               Motor de la partida
    models.dart             Estado: órganos, registro, burbujas, partículas
    observable.dart         Avisos de cambio sin depender de Flutter
    repositories.dart       Interfaces de guardado (las implementa data/)
  data/                     Guardado con SharedPreferences y serialización JSON
  presentation/
    app.dart, screens/, widgets/, state/, theme/
    body/                   Dibujo del cuerpo
      geometry/             Formas: siluetas (body_spec), órganos (anatomy), utilidades
      layout/               Lienzo, puntos de referencia y etiquetas
      styles/               Un archivo por estilo visual + registro
      layers/               Capas del mapa (fondo, cuerpo, infección, rutas...)
      body_painter.dart     Compone las capas
      body_view.dart        Widget y toques
```

### Modificar el dibujo del cuerpo

- **Cambiar un estilo:** edita su archivo en `presentation/body/styles/`. Los colores de cada estilo están como constantes al principio de la clase.
- **Crear un estilo:** copia uno, cambia `id`, `name` y `description`, implementa `paintBackground` y `paintAnatomy`, y sobrescribe si quieres `infectionColor`, `paintColony` o `paintInfectedArea`. Después añádelo a la lista de `style_registry.dart`.
- **Cambiar una silueta:** ajusta las articulaciones y anchuras en `geometry/body_spec.dart`. El contorno, los músculos y los huesos de las extremidades se recalculan solos.
- **Cambiar la forma de un órgano:** `geometry/anatomy.dart`. Si lo mueves, revisa su punto en `layout/body_layout.dart`.
- **Añadir un efecto:** crea una clase que extienda `BodyLayer` en `layers/` y añádela a `defaultBodyLayers` en `body_painter.dart`.
- **Colores de órganos, rutas y patógenos:** `theme/palette.dart`.

Para comparar el antes y el después de un cambio visual:

```bash
SHOTS=/tmp/capturas flutter test test/presentation/render_shots_test.dart
```

## Equilibrio

Los números clave están en `lib/domain/game.dart` (`tick()`): crecimiento `.034`, contagio `.018`, velocidad de la cura `.00085`, y en `brainFactor()` lo difícil que es entrar al cerebro.

Tipografías: Unbounded y Rubik (licencia SIL Open Font, en `assets/fonts`).
