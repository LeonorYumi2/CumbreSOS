# Cumbre SOS

Cumbre SOS es una aplicación móvil Flutter para apoyar la seguridad de
andinistas y la coordinación con rescatistas. La aplicación ofrece roles de
andinista y rescatista, lectura y simulación de acelerómetro, detección de
posible caída, confirmación/alerta, seguimiento de ubicación, consulta del
clima e intercambio de eventos y mensajes.

> **Estado de verificación:** hay lógica, interfaz y pruebas automatizadas en el
> repositorio. `flutter analyze` y `flutter test` pasaron en la revisión actual.
> Las pruebas manuales de aceptación aún están pendientes; en particular, la
> mensajería en tiempo real debe verificarse con dos dispositivos reales.
> Consulte [`verificacion.md`](verificacion.md); no se presentan resultados ni
> capturas manuales que no se hayan obtenido.

## Tecnologías y servicios

- **Flutter y Dart:** aplicación multiplataforma y lenguaje de la lógica.
- **Supabase (`supabase_flutter`):** persistencia y streams de eventos,
  posiciones y mensajes. Su nivel gratuito reduce el costo de un prototipo
  académico de bajo tráfico; cuotas, condiciones y disponibilidad pueden
  cambiar y no constituyen una garantía para producción.
- **OpenStreetMap (`flutter_map`):** mapa base con teselas de
  `tile.openstreetmap.org`. La cartografía abierta evita contratar un proveedor
  comercial para la demostración. Las teselas públicas están sujetas a su
  política de uso y requieren atribución; no son un servicio ilimitado ni con
  SLA.
- **Geolocator:** acceso a ubicación, sujeto al permiso y a la disponibilidad
  de GPS del dispositivo.
- **sensors_plus:** lecturas del acelerómetro físico.
- **Open-Meteo (`http`):** clima actual sin clave para el uso gratuito
  compatible con sus condiciones; el cliente reintenta errores transitorios y
  limita los intentos. Revise las condiciones de uso y atribución del proveedor
  antes de distribuir la aplicación.
- **UUID (`uuid`):** identificadores de eventos.

El uso de planes gratuitos reduce el costo de desarrollo y demostración, no
elimina límites, requisitos de red, atribución, privacidad ni la necesidad de
un plan alternativo ante interrupciones. Cumbre SOS no sustituye los servicios
oficiales de emergencia.

## Arquitectura MVVM

- **View:** pantallas en `lib/views/` y componentes en `lib/widgets/`; presentan
  el estado y envían acciones al ViewModel.
- **ViewModel:** `SessionViewModel` (`lib/viewmodels/`) mantiene una sesión por
  rol, coordina operaciones y publica el estado observable.
- **Model:** modelos inmutables de dominio como `FallEvent`, `GeoPoint`,
  `Weather` y `ChatMessage` en `lib/models/session.dart`.
- **Repository y servicios:** `SessionRepository` abstrae persistencia y
  streams; `lib/services/` encapsula sensores, ubicación y clima.

Las vistas escuchan el ViewModel, que inicializa el repositorio cuando se
inicia una sesión y libera suscripciones/timers al salir mediante
`endSession()`. El contrato de integración y las interfaces públicas están en
[`lib/core/integration_contract.md`](lib/core/integration_contract.md).

## Detector de caída y simulador

La magnitud de aceleración se calcula a partir de los tres ejes:

`sqrt(x² + y² + z²)` en m/s².

En reposo, la magnitud se aproxima a la gravedad terrestre (9,8 m/s²). Un
impacto aislado no declara una caída: `FallDetector` exige primero una lectura
inferior al umbral de caída libre (3 m/s² por defecto) y luego una lectura de
impacto (22 m/s² por defecto) dentro de una ventana de 1 segundo. Los umbrales
son configurables en el detector; deben validarse con distintos dispositivos y
no convierten la app en un sistema certificado de seguridad.

El simulador cambia la fuente a `simulated` y alimenta el mismo `FallDetector`
que procesa el acelerómetro real. `simulateFall()` emite una lectura de caída
libre y posteriormente un impacto; cambiar la fuente se bloquea durante una
cuenta regresiva.

Ante una posible caída, la cuenta dura 20 segundos. “Estoy bien” cancela y
registra la resolución; si no hay respuesta, se confirma y registra la alerta.
La sesión del andinista publica posiciones cada 15 segundos y cancela el
seguimiento al cerrarse.

## Configuración de Supabase

1. Cree un proyecto Supabase. El repositorio espera estas tablas, con `id` como
   clave primaria y `created_at` ordenable:
   - `positions`: `id` (UUID con valor predeterminado),
     `created_at` (timestamp con valor predeterminado), `latitude`,
     `longitude`, `accuracy`.
   - `messages`: `id` (UUID con valor predeterminado), `created_at` (timestamp
     con valor predeterminado), `sender`, `body`.
   - `fall_events`: `id` (UUID), `created_at` (timestamp), `source`, `status`,
     `latitude` y `longitude` (coordenadas opcionales).
2. Habilite Realtime para las tres tablas. Configure RLS y políticas de lectura
   e inserción de acuerdo con la identidad/autorización que vaya a usar; el
   cliente anon no debe recibir acceso amplio a datos personales en una
   publicación real.
3. Obtenga la **URL del proyecto** y la **clave pública `anon`/publishable**.
   Son valores de cliente, no sustituyen las políticas RLS.
4. La aplicación valida que la URL use HTTPS y que la clave tenga formato de
   clave pública (`sb_publishable_` o JWT con `role: anon`). No incluya
   contraseñas, claves privadas ni `service_role` en la app, el
   repositorio, capturas o argumentos guardados en scripts. `service_role`
   omite RLS y solo debe usarse en un entorno de servidor seguro.
5. Proporcione los valores al ejecutar mediante `--dart-define`:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://<proyecto>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<clave-publica>
```

En CI, use variables/secretos protegidos para no registrar valores sensibles.
No se deben confundir los valores de cliente con credenciales secretas; si una
clave pública se incluye en una captura, oculte identificadores del proyecto
cuando el contexto académico así lo requiera.

## Ejecutar y verificar

Requisitos: Flutter compatible con la restricción de Dart de `pubspec.yaml`,
Android SDK para compilar Android y un dispositivo/emulador para pruebas de
sensores, ubicación y permisos.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Las pruebas automatizadas cubren el detector, simulador, cuenta regresiva,
resoluciones, seguimiento, errores/reintentos y actualización de historial.
Los permisos reales de GPS, sensores físicos y comunicación entre dos
dispositivos deben complementarse con pruebas manuales; registrar únicamente
resultados realmente observados en [`verificacion.md`](verificacion.md).

## Compilar APK release

```powershell
flutter pub get
flutter build apk --release `
  --dart-define=SUPABASE_URL=https://<proyecto>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<clave-publica>
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. En la
configuración Android actual, el tipo release usa la firma de depuración: el
artefacto sirve para una compilación de prueba, pero no está listo para
publicación. Para distribuirlo, configure una clave de firma release fuera del
repositorio y proteja sus credenciales.

## Evidencias

Guarde capturas reales, con datos personales y coordenadas sensibles ocultos,
en [`evidencias/README.md`](evidencias/README.md). No añada capturas simuladas
ni imágenes de ejemplo como si fueran resultados de ejecución.
