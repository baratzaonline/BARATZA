# Baratza – ayuda para la huerta (versión 0.4)

Aplicación Flutter para Android. Fase 1 = núcleo local, sin servidor:

- Perfil (nombre y foto opcional) e idioma castellano / euskera.
- Varias fichas de huerta: nombre y ubicación (país → provincia → pueblo).
- Plano: largo, ancho, pasillos; elegir cultivos (con buscador), la app propone
  cantidades; la cantidad se cambia con + / − o escribiéndola; el marco de
  plantación recomendado se puede modificar por cultivo (toca el lápiz); el
  dibujo esquemático (norte arriba) usa un icono por cultivo.
- Catálogo de 45 cultivos con marco de plantación, riego, meses de siembra y
  cosecha y cómo plantar. Los datos son orientativos (clima templado/atlántico).
- Menú inferior: Mis huertas · De temporada (qué sembrar/cosechar cada mes) ·
  Calendario (versión básica mensual por huerta).
- Logo (brote) generado con flutter_launcher_icons a partir de assets/icon/.

Todo se guarda en el móvil. Calendario semana a semana, avisos, compartir
huerta y zonas climáticas llegan en las fases siguientes.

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
dart run flutter_launcher_icons
flutter test
flutter run            # con el móvil conectado
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.
Para Google Play se usa `flutter build appbundle` (AAB).

## Pendiente

- Revisar los textos en euskera (borrador).
- Listado completo de municipios (ahora: Euskadi y Navarra + capitales).
- Novedades 0.3: cuaderno de huerta (fechas reales de siembra/plantación/cosecha/notas), rotación de cultivos con avisos respecto al año anterior, buenos y malos vecinos (el plano separa malos vecinos en camas distintas y avisa si no es posible), y ajuste de fechas por zona (litoral / interior / mediterráneo).
- Novedades 0.4: elegir en qué filas va cada cultivo (botón con el icono de filas en cada cultivo del plano) y dejar un hueco libre en cm antes del cultivo; los que no se asignan se colocan solos en el espacio libre. El plano numera las filas (1 = norte).
- Requiere `flutter_localizations` (ya incluido en pubspec.yaml).
- Pendiente: calendario por semanas y avisos (notificaciones), compartir huerta por enlace/código (Firebase).
