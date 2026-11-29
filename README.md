# Baratza – ayuda para la huerta (fase 1)

Aplicación Flutter para Android. Fase 1 = núcleo local, sin servidor:

- Perfil (nombre y foto opcional) e idioma castellano / euskera.
- Varias fichas de huerta: nombre y ubicación (país → provincia → pueblo).
- Plano: largo, ancho, pasillos; elegir cultivos, la app propone cantidades,
  se pueden modificar, y se dibuja el plano esquemático (norte arriba).
- Catálogo de 15 cultivos con marco de plantación, riego, meses de siembra y
  cosecha y cómo plantar. Los datos son orientativos (clima templado/atlántico).

Todo se guarda en el móvil. Compartir huerta, calendario y avisos llegan en
las fases 2 y 3.

## Compilar el APK

Este proyecto se escribió sin poder ejecutar Flutter, así que **aún no se ha
compilado ni probado en un móvil**. Dos formas de hacerlo:

### A) Con GitHub Actions (sin instalar nada)

1. Crea un repositorio en GitHub y sube esta carpeta.
2. En la pestaña *Actions* ejecuta "Build APK" (o haz push a `main`).
3. Descarga el artefacto `baratza-apk` (contiene `app-release.apk`) e instálalo
   en el móvil (hay que permitir "instalar apps de orígenes desconocidos").

### B) En tu ordenador

1. Instala Flutter (https://docs.flutter.dev/get-started/install) y Android Studio.
2. En esta carpeta:

```bash
flutter create --platforms=android --project-name baratza --org es.baratza .
rm -f test/widget_test.dart
flutter pub get
flutter test
flutter run            # con el móvil conectado
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.
Para Google Play se usa `flutter build appbundle` (AAB).

## Pendiente

- Revisar los textos en euskera (borrador).
- Listado completo de municipios (ahora: Euskadi y Navarra + capitales).
- Fase 2: calendario por semanas y avisos. Fase 3: compartir. Fase 4: zonas.
