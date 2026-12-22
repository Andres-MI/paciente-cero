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

## Estructura

- `lib/ui/body_spec.dart`: proporciones de cada silueta; el contorno se genera a partir de las articulaciones.
- `lib/game/data.dart`: órganos, rutas, tipos de patógeno, dificultades y las 46 mejoras con sus datos reales.
- `lib/game/engine.dart`: simulación (crecimiento, contagio entre órganos, sistema inmune, fiebre, tratamiento, barrera hematoencefálica) y guardado en JSON.
- `lib/game/storage.dart`: guardado automático de la partida en el dispositivo.
- `lib/ui/anatomy.dart`: geometría del cuerpo y dibujo estático de los órganos (se graba una vez como `Picture`).
- `lib/ui/body_view.dart`: mapa interactivo: infección, rutas animadas, partículas, burbujas de ADN y etiquetas.
- `lib/ui/start_screen.dart`, `game_screen.dart`, `evolution.dart`, `panels.dart`: pantallas.
- `test/`: pruebas del motor (incluye que una buena estrategia puede ganar) y de la interfaz.

## Equilibrio

Los números clave están en `lib/game/engine.dart` (`tick()`): crecimiento `.034`, contagio `.018`, velocidad de la cura `.00085`, y en `brainFactor()` lo difícil que es entrar al cerebro.

Tipografías: Unbounded y Rubik (licencia SIL Open Font, en `assets/fonts`).
