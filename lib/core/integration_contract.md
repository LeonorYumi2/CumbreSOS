# Cumbre SOS · Contrato de integración

Importar package:cumbre_sos/viewmodels/session_view_model.dart (reexporta modelos).
Crear un SessionViewModel(role: Role.andinista) o Role.rescatista por sesión.
Escuchar con ListenableBuilder. Llamar start() una vez y await endSession()
al abandonar el rol, después dispose(). La sesión cerrada no se reutiliza.
Configurar --dart-define=SUPABASE_URL=... y --dart-define=SUPABASE_ANON_KEY=...
con la URL y clave pública de la usuaria. La vista no inicializa servicios.

## Propiedades de solo lectura
- Role role, bool active, Map<String,String> errors por operación.
- SensorSource source (real inicial, simulated), double? reading en m/s².
- AlertState alert (idle, countdown, cancelled, confirmed), int secondsLeft (20 a 0).
  Estado local del andinista. Para rescate usar activeAlert y confirmedAlertCount.
- List<FallEvent> events, List<ChatMessage> messages, List<GeoPoint> positions
  en orden cronológico, GeoPoint? location, Weather? weather. location es la
  lectura local del andinista o la última posición publicada para rescate.
- Modelos posicionales inmutables con propiedades del mismo nombre
  - GeoPoint(double latitude, double longitude, double accuracy)
  - Weather(double temperature, double windSpeed) en °C y km/h
  - ChatMessage(String id, String sender, String body, DateTime createdAt)
  - FallEvent(String id, String status, SensorSource source, double? latitude,
    double? longitude, DateTime createdAt). status es cancelled o confirmed.

## Métodos
- void start(), Future<void> endSession(), Future<bool> sendMessage(String body),
  Future<void> refreshWeather() para ambos roles.
- Solo andinista usa Future<void> requestLocation(), void changeSource(SensorSource value),
  void setSimulatedReading(double value) de 0 a 40, void simulateFall(),
  Future<void> confirmSafe() para Estoy bien. Cambiar a simulated antes de simular.
  Durante la cuenta se bloquea el cambio de fuente. Ambas resoluciones se registran.
- Para pruebas se puede inyectar en SessionViewModel los argumentos opcionales
  repository (SessionRepository), gps (LocationService), climate (WeatherService),
  sensor (AccelerationSource para real). Ver lib/repositories/session_repository.dart
  y lib/services/{location_service,weather_service,acceleration}.dart.
  FallDetector({double freeFall, double impact, Duration window}) en acceleration.dart
  expone bool add(Acceleration sample), void reset(). Acceleration(double x,
  double y, double z, Duration time) expone magnitude y usa tiempo monotónico.
  SimulatedSource() expone readings, setReading(double), simulateFall() y dispose().

## Confirmación de escrituras para Antigravity

- `DateTime? lastLocationSentAt` es la hora local del dispositivo al recibir
  confirmación de la escritura de posición. Es null hasta el primer éxito.
  Un error conserva la hora anterior. Leerla directamente al reconstruir la vista.
- `AlertDeliveryState alertDelivery` describe la resolución actual del andinista.
  `idle` sin resolución, `pending` durante la cuenta, `sending` mientras se escribe,
  `registered` al confirmar tanto el evento como el mensaje de sistema y `error`
  si falta la conexión configurada o falla alguna escritura. Consultar
  `errors['backend']`, `errors['saveEvent']` y `errors['systemMessage']`.
  Las escrituras son independientes y puede haber éxito parcial.
  Mostrar "Alerta registrada" solo con `alert == AlertState.confirmed` y
  `alertDelivery == AlertDeliveryState.registered`. Esto no acredita lectura por
  el rescatista. Con `AlertState.cancelled` se registra una cancelación.
- `Future<bool> sendMessage(String body)` devuelve true solo si Supabase
  confirma el mensaje. Devuelve false ante error, texto vacío, sesión inactiva
  o falta de configuración. Usar `Future<bool> Function(String)` en el chat.
  Limpiar el borrador solo si `await onSend(text)` devuelve true y sigue intacto.
- `FallEvent? activeAlert` devuelve el último evento solo si es confirmed.
  `int confirmedAlertCount` cuenta solo confirmed del historial disponible.
  Usarlo en ambos contadores de rescate. Reservar `events` para el historial
  completo, que también incluye cancelled.
