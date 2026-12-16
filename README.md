# Cumbre SOS

Cumbre SOS es una aplicación móvil Flutter para apoyar la seguridad de
andinistas y la coordinación con rescatistas. El flujo previsto incluye
detección de una posible caída, confirmación de seguridad, alerta, seguimiento
de ubicación, consulta del clima y mensajería.

> **Estado del repositorio:** la configuración declara las dependencias de la
> aplicación, pero la lógica y la interfaz aún no están integradas en este
> árbol. El único contrato disponible es
> [`lib/core/integration_contract.md`](lib/core/integration_contract.md).
> Las descripciones de arquitectura y comportamiento de abajo documentan el
> diseño acordado; no son evidencia de que esas funciones estén implementadas
> o verificadas. Consulte [`verificacion.md`](verificacion.md) para el estado
> de cada escenario.

## Tecnologías y servicios

- **Flutter y Dart:** aplicación multiplataforma y lenguaje de la lógica.
- **Supabase (`supabase_flutter`):** autenticación, persistencia y sincronización
  prevista para eventos y mensajes. El plan gratuito es suficiente para un
  prototipo académico de bajo tráfico; sus cuotas y condiciones pueden cambiar
  y no ofrecen garantía de disponibilidad de producción.
- **OpenStreetMap (`flutter_map`):** representación prevista de mapas con
  cartografía abierta y sin una licencia de mapas comercial para el prototipo.
  Los servidores públicos de teselas tienen políticas y límites de uso: se
  debe atribuir correctamente el mapa y respetar las condiciones del proveedor.
- **Geolocator:** acceso a ubicación del dispositivo, sujeto al permiso del
  usuario y a la disponibilidad del GPS.
- **sensors_plus:** lectura prevista de acelerómetro y sensores compatibles.
- **HTTP (`http`):** solicitudes a un proveedor de clima. El proveedor y su
  endpoint todavía no constan en la implementación disponible; se recomienda
  un plan gratuito adecuado al uso académico, revisando límites y atribución.
- **UUID (`uuid`):** identificadores únicos para registros locales/remotos.

El uso de planes gratuitos reduce el costo de desarrollo y demostración, no
elimina límites, requisitos de red, atribución, privacidad ni la necesidad de
un plan alternativo ante interrupciones. Cumbre SOS no sustituye los servicios
oficiales de emergencia.

## Arquitectura prevista: MVVM

- **View:** pantallas Flutter; presenta el estado y envía acciones, sin
  inicializar servicios de plataforma.
- **ViewModel:** `SessionViewModel` mantiene el estado de una sesión y expone
  operaciones para la vista. El contrato de integración define roles,
  lecturas del sensor, cuenta regresiva, alertas, posiciones, clima e historial.
- **Model:** modelos inmutables de dominio como `FallEvent`, `GeoPoint`,
  `Weather` y `ChatMessage`.
- **Repository y servicios:** el repositorio gestiona datos/sincronización;
  servicios separados encapsulan sensores, ubicación, clima y Supabase.

La vista escucha el `SessionViewModel` con `ListenableBuilder`, inicia una
sesión una vez y la cierra con `endSession()` al salir. El ViewModel y las
dependencias deben liberarse al terminar. Esta estructura es la interfaz
acordada; las clases concretas aún no están en este checkout.

## Detector de caída y simulador (diseño acordado)

La magnitud de aceleración se calcula a partir de los tres ejes:

`sqrt(x² + y² + z²)` en m/s².

En reposo, la magnitud debe aproximarse a la gravedad terrestre
(aproximadamente 9,8 m/s²). Un impacto aislado no basta para declarar una caída:
el detector debe observar una fase de caída libre y un impacto dentro de una
ventana temporal configurable (`FallDetector`). Los umbrales concretos deben
validarse contra la implementación y dispositivos reales antes de usarse como
sistema de seguridad.

El simulador debe cambiar la fuente a `simulated` y alimentar el mismo detector
que procesa el acelerómetro real. No debe mantener una segunda implementación
de las reglas de detección. La interfaz prevista permite ajustar una lectura y
generar una secuencia simulada; el cambio de fuente se bloquea durante una
cuenta regresiva.

Ante una posible caída, la cuenta prevista dura 20 segundos. “Estoy bien”
cancela y registra la resolución; si no hay respuesta, se confirma la alerta.
La publicación periódica de posiciones prevista es cada 15 segundos mientras
la sesión siga activa, y debe detenerse al salir.

## Configuración de Supabase

1. Cree un proyecto Supabase y configure las tablas, políticas de seguridad
   (RLS) y autenticación que requiera el backend.
2. Obtenga la **URL del proyecto** y la **clave pública `anon`/publishable**.
   Son valores de cliente, no sustituyen las políticas RLS.
3. No incluya contraseñas, claves privadas ni `service_role` en la app, el
   repositorio, capturas o argumentos guardados en scripts. `service_role`
   omite RLS y solo debe usarse en un entorno de servidor seguro.
4. Proporcione los valores al ejecutar mediante `--dart-define`:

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

Las pruebas de funciones que dependen de permisos, GPS o dos usuarios deben
complementarse con pruebas manuales en dispositivos; registrar únicamente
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
