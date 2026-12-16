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
  Estado local del andinista. Para rescate consultar events.lastOrNull y su status.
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
- void start(), Future<void> endSession(), Future<void> sendMessage(String body),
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
