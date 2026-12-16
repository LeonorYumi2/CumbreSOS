import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/session.dart';
import '../repositories/session_repository.dart';
import '../services/acceleration.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
export '../models/session.dart';

enum AlertDeliveryState { idle, pending, sending, registered, error }

class SessionViewModel extends ChangeNotifier {
  SessionViewModel({
    required this.role,
    SessionRepository? repository,
    LocationService? gps,
    WeatherService? climate,
    AccelerationSource? sensor,
  }) : _repo = repository,
       _gps = gps ?? LocationService(),
       _climate = climate ?? WeatherService(),
       _sensor = sensor ?? RealSource();

  final Role role;
  SessionRepository? _repo;
  final LocationService _gps;
  final WeatherService _climate;
  final AccelerationSource _sensor;
  final _simulation = SimulatedSource();
  final _detector = FallDetector();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  StreamSubscription<Acceleration>? _samples;
  Timer? _tracking, _ticker, _deadline;
  final _elapsed = Stopwatch();
  bool _active = false, _disposed = false, _locating = false, _fetching = false;
  Future<void>? _closing;
  final _pendingWrites = <Future<bool>>{};
  final _errors = <String, String>{};
  List<GeoPoint> _positions = const [];
  List<ChatMessage> _messages = const [];
  List<FallEvent> _events = const [];
  GeoPoint? _local;
  Weather? _weather;
  SensorSource _source = SensorSource.real;
  double? _reading;
  AlertState _alert = AlertState.idle;
  int _seconds = 0;
  DateTime? _lastLocationSentAt;
  AlertDeliveryState _delivery = AlertDeliveryState.idle;
  int _resolution = 0;

  DateTime? get lastLocationSentAt => _lastLocationSentAt;
  AlertDeliveryState get alertDelivery => _delivery;
  FallEvent? get activeAlert {
    final latest = events.lastOrNull;
    return latest?.status == 'confirmed' ? latest : null;
  }

  int get confirmedAlertCount =>
      events.where((event) => event.status == 'confirmed').length;

  bool get active => _active;
  bool get _climber => active && role == Role.andinista;
  Map<String, String> get errors => Map.unmodifiable(_errors);
  List<GeoPoint> get positions => _positions;
  List<ChatMessage> get messages => _messages;
  List<FallEvent> get events => _events;
  GeoPoint? get location =>
      role == Role.andinista ? _local : positions.lastOrNull;
  Weather? get weather => _weather;
  SensorSource get source => _source;
  double? get reading => _reading;
  AlertState get alert => _alert;
  int get secondsLeft => _seconds;

  void _update() {
    if (active && !_disposed) notifyListeners();
  }

  void _error(String key, Object error) {
    if (!active) return;
    _errors[key] = error.toString();
    _update();
  }

  Future<bool> _run(String key, Future<void> Function() operation) async {
    if (!active) return false;
    try {
      await operation();
      if (_errors.remove(key) != null) _update();
      return true;
    } catch (e) {
      _error(key, e);
      return false;
    }
  }

  // No cerrar el cliente hasta terminar las escrituras ya iniciadas.
  Future<bool> _write(String key, Future<void> Function() operation) {
    final pending = _run(key, operation);
    _pendingWrites.add(pending);
    return pending.whenComplete(() => _pendingWrites.remove(pending));
  }

  void _listen<T>(
    String key,
    Stream<List<T>> stream,
    void Function(List<T>) accept,
  ) {
    _subscriptions.add(
      stream.listen((rows) {
        if (!active) return;
        _errors.remove(key);
        accept(List<T>.unmodifiable(rows));
        _update();
      }, onError: (Object e) => _error(key, e)),
    );
  }

  void start() {
    if (active || _closing != null || _disposed) return;
    _active = true;
    try {
      final backend = _repo ??= SupabaseSessionRepository();
      _listen('messages', backend.messages, (rows) => _messages = rows);
      _listen('events', backend.events, (rows) => _events = rows);
      _listen('positions', backend.positions, (rows) {
        _positions = rows;
        if (role == Role.rescatista && location != null && weather == null) {
          unawaited(refreshWeather());
        }
      });
    } catch (e) {
      _errors['backend'] = e.toString();
    }
    if (_climber) {
      _connect();
      if (!_climber) return;
      _tracking = Timer.periodic(
        const Duration(seconds: 15),
        (_) => unawaited(_locate(false)),
      );
      unawaited(requestLocation());
    }
    _update();
  }

  Future<void> requestLocation() => _locate(true);
  Future<void> _locate(bool prompt) async {
    if (!_climber || _locating) return;
    _locating = true;
    await _run('location', () async {
      final point = await _gps.locate(requestPermission: prompt);
      if (!_climber) return;
      _local = point;
      _update();
      if (weather == null) unawaited(refreshWeather());
      final backend = _repo;
      if (backend != null) {
        unawaited(_publishPosition(backend, point));
      }
    });
    _locating = false;
  }

  Future<void> _publishPosition(
    SessionRepository backend,
    GeoPoint point,
  ) async {
    final saved = await _write(
      'savePosition',
      () => backend.savePosition(point),
    );
    if (!saved || !_climber) return;
    _lastLocationSentAt = DateTime.now();
    _update();
  }

  Future<void> refreshWeather() async {
    if (!active || _fetching) return;
    final point = location;
    if (point == null) {
      _error('weather', 'Ubicación del andinista pendiente');
      return;
    }
    _fetching = true;
    await _run('weather', () async {
      final result = await _climate.fetch(point);
      if (!active) return;
      _weather = result;
      _update();
    });
    _fetching = false;
  }

  Future<bool> sendMessage(String body) async {
    final backend = _repo;
    if (body.trim().isEmpty || backend == null) return false;
    return _write('send', () => backend.send(role.name, body.trim()));
  }

  void changeSource(SensorSource value) {
    if (!_climber || alert == AlertState.countdown || source == value) return;
    _source = value;
    _connect();
    _update();
  }

  void _connect() {
    unawaited(_samples?.cancel());
    _simulation.stop();
    _detector.reset();
    _reading = null;
    _errors.remove('sensor');
    final selected = source;
    try {
      final input = selected == SensorSource.real ? _sensor : _simulation;
      _samples = input.readings.listen((sample) {
        if (!_climber || source != selected) return;
        _reading = sample.magnitude;
        if (alert != AlertState.countdown && _detector.add(sample)) {
          _beginCountdown();
        }
        _update();
      }, onError: (Object e) => _error('sensor', e));
      if (selected == SensorSource.simulated) _simulation.setReading(9.81);
    } catch (e) {
      _error('sensor', e);
    }
  }

  void setSimulatedReading(double value) {
    if (_climber && source == SensorSource.simulated) {
      _simulation.setReading(value);
    }
  }

  void simulateFall() {
    if (_climber &&
        source == SensorSource.simulated &&
        alert != AlertState.countdown) {
      _simulation.simulateFall();
    }
  }

  static const _limit = Duration(seconds: 20);
  void _beginCountdown() {
    _resolution++;
    _delivery = AlertDeliveryState.pending;
    _errors.remove('saveEvent');
    _errors.remove('systemMessage');
    _alert = AlertState.countdown;
    _seconds = _limit.inSeconds;
    _elapsed
      ..reset()
      ..start();
    _deadline = Timer(_limit, () => unawaited(_resolve(false)));
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds = (_limit.inSeconds - timer.tick).clamp(0, 20);
      _update();
    });
  }

  Future<void> confirmSafe() => _resolve(_elapsed.elapsed < _limit);
  Future<void> _resolve(bool safe) async {
    if (!_climber || alert != AlertState.countdown) return;
    _stopCountdown();
    _alert = safe ? AlertState.cancelled : AlertState.confirmed;
    final point = location;
    final event = FallEvent(
      const Uuid().v4(),
      alert.name,
      source,
      point?.latitude,
      point?.longitude,
      DateTime.now().toUtc(),
    );
    final body = safe
        ? 'El andinista está bien'
        : '¡Alerta! Caída confirmada del andinista. Se requiere asistencia.';
    final backend = _repo;
    if (backend == null) {
      _delivery = AlertDeliveryState.error;
      _update();
      return;
    }
    final current = _resolution;
    _delivery = AlertDeliveryState.sending;
    final writes = Future.wait([
      _write('saveEvent', () => backend.saveEvent(event)),
      _write('systemMessage', () => backend.send('sistema', body)),
    ]);
    _update();
    final results = await writes;
    // Una respuesta tardía no debe resolver otra cuenta regresiva.
    if (!_climber || current != _resolution) return;
    _delivery = results.every((ok) => ok)
        ? AlertDeliveryState.registered
        : AlertDeliveryState.error;
    _update();
  }

  void _stopCountdown() {
    _deadline?.cancel();
    _ticker?.cancel();
    _elapsed.stop();
    _seconds = 0;
    _detector.reset();
  }

  Future<void> endSession() => _closing ??= _shutdown();
  Future<void> _shutdown() async {
    _active = false;
    _tracking?.cancel();
    _stopCountdown();
    _alert = AlertState.idle;
    _delivery = AlertDeliveryState.idle;
    _climate.dispose();
    final cancellations = [
      if (_samples != null) _samples!.cancel(),
      for (final sub in _subscriptions) sub.cancel(),
    ];
    _simulation.dispose();
    try {
      await Future.wait([...cancellations, ..._pendingWrites]);
    } finally {
      await _repo?.close();
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(endSession());
    super.dispose();
  }
}
