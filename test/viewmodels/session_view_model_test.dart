import 'dart:async';

import 'package:cumbre_sos/models/session.dart';
import 'package:cumbre_sos/repositories/session_repository.dart';
import 'package:cumbre_sos/services/acceleration.dart';
import 'package:cumbre_sos/services/location_service.dart';
import 'package:cumbre_sos/services/weather_service.dart';
import 'package:cumbre_sos/viewmodels/session_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SessionViewModel createViewModel({
    required Role role,
    required _FakeRepository repository,
    _FakeLocationService? gps,
    _FakeWeatherService? climate,
  }) {
    final viewModel = SessionViewModel(
      role: role,
      repository: repository,
      gps: gps ?? _FakeLocationService(),
      climate:
          climate ?? _FakeWeatherService((_) async => const Weather(12, 8)),
      sensor: _EmptyAccelerationSource(),
    );
    addTearDown(() async {
      await viewModel.endSession();
      viewModel.dispose();
    });
    return viewModel;
  }

  Future<void> beginSimulatedFall(
    WidgetTester tester,
    SessionViewModel viewModel,
  ) async {
    viewModel.changeSource(SensorSource.simulated);
    viewModel.simulateFall();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
  }

  testWidgets('starts a role session and closes it on exit', (tester) async {
    final repository = _FakeRepository();
    final viewModel = createViewModel(
      role: Role.rescatista,
      repository: repository,
    );

    print('before start');
    viewModel.start();
    print('after start');
    expect(viewModel.active, isTrue);

    print('before end');
    await viewModel.endSession();
    print('after end');

    expect(viewModel.active, isFalse);
    expect(repository.closed, isTrue);
  });

  testWidgets('shows a 20 second countdown for a simulated fall', (
    tester,
  ) async {
    final viewModel = createViewModel(
      role: Role.andinista,
      repository: _FakeRepository(),
    );
    viewModel.start();
    await tester.pump();

    await beginSimulatedFall(tester, viewModel);

    expect(viewModel.alert, AlertState.countdown);
    expect(viewModel.secondsLeft, 20);
    await tester.pump(const Duration(seconds: 5));
    expect(viewModel.secondsLeft, 15);
  });

  testWidgets('Estoy bien cancels the alert and records a system message', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final viewModel = createViewModel(
      role: Role.andinista,
      repository: repository,
    );
    viewModel.start();
    await tester.pump();
    await beginSimulatedFall(tester, viewModel);

    await viewModel.confirmSafe();

    expect(viewModel.alert, AlertState.cancelled);
    expect(repository.savedEvents.single.status, 'cancelled');
    expect(repository.sent.single.sender, 'sistema');
    expect(repository.sent.single.body, 'El andinista está bien');
  });

  testWidgets('confirms an alert and records it when the countdown expires', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final viewModel = createViewModel(
      role: Role.andinista,
      repository: repository,
    );
    viewModel.start();
    await tester.pump();
    await beginSimulatedFall(tester, viewModel);

    await tester.pump(const Duration(seconds: 20));
    await tester.pump();

    expect(viewModel.alert, AlertState.confirmed);
    expect(repository.savedEvents.single.status, 'confirmed');
    expect(repository.sent.single.sender, 'sistema');
    expect(repository.sent.single.body, contains('Caída confirmada'));
  });

  testWidgets('publishes locations every 15 seconds and stops on exit', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final gps = _FakeLocationService();
    final viewModel = createViewModel(
      role: Role.andinista,
      repository: repository,
      gps: gps,
    );
    viewModel.start();
    await tester.pump();
    await tester.pump();
    expect(gps.calls, 1);
    expect(repository.savedPositions, hasLength(1));

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(gps.calls, 2);
    expect(repository.savedPositions, hasLength(2));

    await viewModel.endSession();
    await tester.pump(const Duration(seconds: 30));
    expect(gps.calls, 2);
  });

  testWidgets('surfaces a denied location permission', (tester) async {
    final viewModel = createViewModel(
      role: Role.andinista,
      repository: _FakeRepository(),
      gps: _FakeLocationService(
        error: StateError('Permiso de ubicación denegado.'),
      ),
    );
    viewModel.start();
    await tester.pump();
    await tester.pump();

    expect(viewModel.errors['location'], contains('Permiso de ubicación'));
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
    final viewModel = createViewModel(
      role: Role.andinista,
      repository: _FakeRepository(),
      climate: climate,
    );
    viewModel.start();
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(viewModel.errors['weather'], contains('API de clima'));

    await viewModel.refreshWeather();

    expect(viewModel.weather?.temperature, 11);
    expect(viewModel.errors.containsKey('weather'), isFalse);
  });

  testWidgets('receives live repository history and chat messages', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final viewModel = createViewModel(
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
  });
}

const _point = GeoPoint(-0.2, -78.5, 5);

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
