# Cumbre SOS

Cumbre SOS es una aplicación móvil Flutter para apoyar la seguridad de
andinistas y la coordinación con rescatistas. La aplicación ofrece roles de
andinista y rescatista, lectura y simulación de acelerómetro, detección de
posible caída, confirmación/alerta, seguimiento de ubicación, consulta del
clima e intercambio de eventos y mensajes.

La [matriz de aceptación](verificacion.md) reúne los 12 escenarios y sus
evidencias. Se comprobó la integración con Supabase real y un emulador
Android. El acelerómetro físico y el chat entre dos teléfonos siguen pendientes.

## Tecnologías y servicios

- **Flutter y Dart:** permiten compartir modelos, lógica y pruebas entre plataformas y reconstruir las vistas al cambiar el estado.
- **Supabase (`supabase_flutter`):** persistencia y streams de eventos,
  posiciones y mensajes. Su nivel gratuito reduce el costo de un prototipo
  académico de bajo tráfico; cuotas, condiciones y disponibilidad pueden
  cambiar y no constituyen una garantía para producción.
- **OpenStreetMap (`flutter_map`):** mapa base con teselas de
  `tile.openstreetmap.org`. La cartografía abierta evita contratar un proveedor
  comercial para la demostración. Las teselas públicas están sujetas a su
  política de uso y requieren atribución; no son un servicio ilimitado ni con
  SLA.
- **Geolocator:** unifica los permisos y las lecturas de posición y precisión del dispositivo.
- **sensors_plus:** expone el acelerómetro con gravedad, necesario para distinguir el reposo de la caída libre.
- **Open-Meteo (`http`):** clima actual sin clave para el uso gratuito
  compatible con sus condiciones; el cliente reintenta errores transitorios y
  limita los intentos. Revise las condiciones de uso y atribución del proveedor
  antes de distribuir la aplicación.
- **UUID (`uuid`):** genera identificadores de eventos antes de insertar cada registro.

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

Para la demostración con el proyecto existente, conserve sus tablas y políticas.
El cliente usa los siguientes campos de PostgreSQL.

| Tabla | Campos |
|---|---|
| `positions` | `id` numérico generado, `latitude`, `longitude`, `accuracy`, `created_at` |
| `messages` | `id` numérico generado, `sender`, `body`, `created_at` |
| `fall_events` | `id` UUID, `status`, `source`, `latitude`, `longitude`, `created_at` |

1. Confirme que cada tabla tenga `id` como clave primaria y esté incluida en
   la publicación `supabase_realtime`. El servidor genera la fecha de posiciones
   y mensajes. El cliente envía la fecha UTC y el UUID de cada caída.
2. El cliente público requiere lectura e inserción en las tres tablas.
   Revise los permisos y las políticas RLS en un entorno académico aislado.
   [schema.sql](schema.sql) es una referencia para una base vacía reconstruida
   con los campos observados. No se ejecutó sobre el proyecto ni reproduce sus
   políticas. Deja RLS habilitado sin políticas públicas. Una base nueva requiere
   configurar el acceso antes de usarla.
3. Cree el archivo local a partir de la plantilla solo si todavía no existe.

```powershell
if (!(Test-Path .env)) { Copy-Item .env.example .env }
```

4. Complete `SUPABASE_URL` con la URL HTTPS del proyecto y
   `SUPABASE_ANON_KEY` con la clave pública publishable o anon.
   El archivo se inyecta al compilar. Tras cambiarlo, detenga la aplicación
   y vuelva a ejecutarla con el argumento indicado abajo.
   `.env` está excluido de Git. Los valores incluidos en una app compilada
   pueden recuperarse. Nunca incorpore claves secretas o `service_role`.

## Limitaciones del prototipo académico

Los roles se seleccionan en el dispositivo sin Supabase Auth. Cualquier
cliente con acceso puede declarar un remitente. La aplicación no verifica
identidades ni separa expediciones. Todas las sesiones comparten los datos
y cada flujo carga hasta 500 filas recientes. Use únicamente ubicaciones
y mensajes de prueba. Una instalación pública requeriría autenticación,
autorización por expedición, políticas RLS y controles sobre datos sensibles.

La aplicación necesita red para sincronizar. Las escrituras de evento y mensaje
son independientes y pueden fallar parcialmente. El registro en Supabase no
acredita que un rescatista haya leído la alerta. El seguimiento requiere una
sesión activa y permisos. No se garantiza ejecución en segundo plano ni con
la aplicación cerrada. El detector usa umbrales experimentales y puede
producir falsas alarmas o pasar por alto una caída.

## Ejecutar y verificar

Requisitos: Flutter compatible con la restricción de Dart de `pubspec.yaml`,
Android SDK para compilar Android y un dispositivo/emulador para pruebas de
sensores, ubicación y permisos.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run --dart-define-from-file=.env
```

Las pruebas automatizadas cubren el detector, simulador, cuenta regresiva,
resoluciones, seguimiento, errores/reintentos y actualización de historial.
Los permisos reales de GPS, sensores físicos y comunicación entre dos
dispositivos deben complementarse con pruebas manuales; registrar únicamente
resultados realmente observados en [`verificacion.md`](verificacion.md).

## Compilar APK release

```powershell
flutter pub get
flutter build apk --release --dart-define-from-file=.env
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. En la
configuración Android actual, el tipo release usa la firma de depuración: el
artefacto sirve para una compilación de prueba, pero no está listo para
publicación. Para distribuirlo, configure una clave de firma release fuera del
repositorio y proteja sus credenciales.

## Evidencias

Consulte [la matriz](verificacion.md), [el registro de integración](evidencias/integracion.md)
y [los resultados por prueba](evidencias/pruebas_por_caso.txt). Las imágenes
`ui_*.png` corresponden a la revisión visual de Antigravity. Las capturas
numeradas documentan las comprobaciones posteriores en Android. Las capturas
del mismo chat en roles diferentes se tomaron en un único emulador.
