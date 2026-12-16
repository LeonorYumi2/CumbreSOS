import 'dart:async';

import 'package:cumbre_sos/repositories/session_repository.dart';
import 'package:cumbre_sos/services/acceleration.dart';
import 'package:cumbre_sos/services/location_service.dart';
import 'package:cumbre_sos/services/weather_service.dart';
import 'package:cumbre_sos/viewmodels/session_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts a role session and closes it on exit', () async {
    final repository = _FakeRepository();
    final viewModel = _createViewModel(
      role: Role.rescatista,
      repository: repository,
    );

    viewModel.start();
    expect(viewModel.active, isTrue);

    await viewModel.endSession();

    expect(viewModel.active, isFalse);
    expect(repository.closed, isTrue);
    viewModel.dispose();
  });

  testWidgets('shows a 20 second countdown for a simulated fall', (
    tester,
  ) async {
    final viewModel = _climber();
    viewModel.start();
    await tester.pump();
    await tester.pump();

    await _beginSimulatedFall(tester, viewModel);

    expect(viewModel.alert, AlertState.countdown);
    expect(viewModel.secondsLeft, 20);
    await tester.pump(const Duration(seconds: 5));
    expect(viewModel.secondsLeft, 15);
    _closeViewModel(viewModel);
  });

  testWidgets('Estoy bien cancels the alert and records a system message', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final viewModel = _climber(repository: repository);
    viewModel.start();
    await tester.pump();
    await tester.pump();
    await _beginSimulatedFall(tester, viewModel);

    final confirming = viewModel.confirmSafe();
    await tester.pump();
    await confirming;

    expect(viewModel.alert, AlertState.cancelled);
    expect(repository.savedEvents.single.status, 'cancelled');
    expect(repository.sent.single.sender, 'sistema');
    expect(repository.sent.single.body, 'El andinista está bien');
    _closeViewModel(viewModel);
  });

  testWidgets('confirms an alert and records it when the countdown expires', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final viewModel = _climber(repository: repository);
    viewModel.start();
    await tester.pump();
    await tester.pump();
    await _beginSimulatedFall(tester, viewModel);

    await tester.pump(const Duration(seconds: 20));
    await tester.pump();

    expect(viewModel.alert, AlertState.confirmed);
    expect(repository.savedEvents.single.status, 'confirmed');
    expect(repository.sent.single.sender, 'sistema');
    expect(repository.sent.single.body, contains('Caída confirmada'));
    _closeViewModel(viewModel);
  });

  testWidgets('publishes locations every 15 seconds and stops on exit', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final gps = _FakeLocationService();
    final viewModel = _climber(repository: repository, gps: gps);
    viewModel.start();
    await tester.pump();
    await tester.pump();
    expect(gps.calls, 1);
    expect(repository.savedPositions, hasLength(1));

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(gps.calls, 2);
    expect(repository.savedPositions, hasLength(2));

    _closeViewModel(viewModel);
    await tester.pump(const Duration(seconds: 30));
    expect(gps.calls, 2);
  });

  testWidgets('surfaces a denied location permission', (tester) async {
    final viewModel = _climber(
      gps: _FakeLocationService(
        error: StateError('Permiso de ubicación denegado.'),
      ),
    );
    viewModel.start();
    await tester.pump();
    await tester.pump();

    expect(viewModel.errors['location'], contains('Permiso de ubicación'));
    _closeViewModel(viewModel);
  });

  testWidgets('exposes weather errors and clears them after a retry', (
    tester,
  ) async {
    var attempts = 0;
    final climate = _FakeWeatherService((_) async {
      attempts++;
      if (attempts == 1) throw StateError('API de clima no disponible');
      return const Weather(11, 6);
    });
    final viewModel = _climber(climate: climate);
    viewModel.start();
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(viewModel.errors['weather'], contains('API de clima'));

    final retry = viewModel.refreshWeather();
    await tester.pump();
    await retry;

    expect(viewModel.weather?.temperature, 11);
    expect(viewModel.errors.containsKey('weather'), isFalse);
    _closeViewModel(viewModel);
  });

  testWidgets('receives live repository history and chat messages', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final viewModel = _createViewModel(
      role: Role.rescatista,
      repository: repository,
    );
    viewModel.start();
    final createdAt = DateTime.utc(2026, 12, 16);
    repository.publishEvents([
      FallEvent(
        'event-1',
        'confirmed',
        SensorSource.simulated,
        _point.latitude,
        _point.longitude,
        createdAt,
      ),
    ]);
    repository.publishMessages([
      ChatMessage('message-1', 'sistema', 'Alerta confirmada', createdAt),
    ]);
    repository.publishPositions([_point]);
    await tester.pump();

    expect(viewModel.events.single.id, 'event-1');
    expect(viewModel.events.single.status, 'confirmed');
    expect(viewModel.messages.single.body, 'Alerta confirmada');
    expect(viewModel.location?.latitude, _point.latitude);
    _closeViewModel(viewModel);
  });
}

const _point = GeoPoint(-0.2, -78.5, 5);

SessionViewModel _climber({
  _FakeRepository? repository,
  _FakeLocationService? gps,
  _FakeWeatherService? climate,
}) => _createViewModel(
  role: Role.andinista,
  repository: repository ?? _FakeRepository(),
  gps: gps,
  climate: climate,
);

SessionViewModel _createViewModel({
  required Role role,
  required _FakeRepository repository,
  _FakeLocationService? gps,
  _FakeWeatherService? climate,
}) => SessionViewModel(
  role: role,
  repository: repository,
  gps: gps ?? _FakeLocationService(),
  climate: climate ?? _FakeWeatherService((_) async => const Weather(12, 8)),
  sensor: _EmptyAccelerationSource(),
);

Future<void> _beginSimulatedFall(
  WidgetTester tester,
  SessionViewModel viewModel,
) async {
  viewModel.changeSource(SensorSource.simulated);
  viewModel.simulateFall();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump();
}

void _closeViewModel(SessionViewModel viewModel) {
  unawaited(viewModel.endSession());
  viewModel.dispose();
}

class _EmptyAccelerationSource implements AccelerationSource {
  @override
  Stream<Acceleration> get readings => const Stream.empty();
}

class _FakeLocationService extends LocationService {
  _FakeLocationService({this.error});

  final Object? error;
  int calls = 0;

  @override
  Future<GeoPoint> locate({required bool requestPermission}) async {
    calls++;
    if (error != null) throw error!;
    return _point;
  }
}

class _FakeWeatherService extends WeatherService {
  _FakeWeatherService(this.fetchWeather);

  final Future<Weather> Function(GeoPoint point) fetchWeather;

  @override
  Future<Weather> fetch(GeoPoint point) => fetchWeather(point);
}

class _FakeRepository implements SessionRepository {
  final _positionController = StreamController<List<GeoPoint>>.broadcast(
    sync: true,
  );
  final _messageController = StreamController<List<ChatMessage>>.broadcast(
    sync: true,
  );
  final _eventController = StreamController<List<FallEvent>>.broadcast(
    sync: true,
  );
  final savedPositions = <GeoPoint>[];
  final savedEvents = <FallEvent>[];
  final sent = <({String sender, String body})>[];
  bool closed = false;

  @override
  Stream<List<GeoPoint>> get positions => _positionController.stream;

  @override
  Stream<List<ChatMessage>> get messages => _messageController.stream;

  @override
  Stream<List<FallEvent>> get events => _eventController.stream;

  @override
  Future<void> savePosition(GeoPoint point) async {
    savedPositions.add(point);
  }

  @override
  Future<void> send(String sender, String body) async {
    sent.add((sender: sender, body: body));
  }

  @override
  Future<void> saveEvent(FallEvent event) async {
    savedEvents.add(event);
  }

  void publishMessages(List<ChatMessage> rows) => _messageController.add(rows);
  void publishEvents(List<FallEvent> rows) => _eventController.add(rows);
  void publishPositions(List<GeoPoint> rows) => _positionController.add(rows);

  @override
  Future<void> close() async {
    closed = true;
    unawaited(_positionController.close());
    unawaited(_messageController.close());
    unawaited(_eventController.close());
  }
}
