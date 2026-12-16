import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/session.dart';

class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  final _closed = Completer<void>();
  Future<http.Response> _request(Uri uri) async {
    final result = Completer<http.Response>();
    final timeout = Timer(const Duration(seconds: 6), () {
      result.completeError(
        TimeoutException('Tiempo de espera del clima agotado'),
      );
    });
    try {
      final response = await Future.any<Object?>([
        _client.get(uri),
        result.future,
        _closed.future,
      ]);
      if (response is! http.Response) throw StateError('Servicio cerrado');
      return response;
    } finally {
      timeout.cancel();
    }
  }

  Future<Weather> fetch(GeoPoint point) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': point.latitude.toString(),
      'longitude': point.longitude.toString(),
      'current': 'temperature_2m,wind_speed_10m',
    });
    for (var attempt = 1; !_closed.isCompleted; attempt++) {
      try {
        final response = await _request(uri);
        if (response.statusCode != 200) {
          if (response.statusCode >= 500 || response.statusCode == 429) {
            throw http.ClientException(
              'Open-Meteo HTTP ${response.statusCode}',
            );
          }
          throw StateError('Open-Meteo HTTP ${response.statusCode}');
        }
        final current = jsonDecode(response.body)['current'];
        if (current is! Map ||
            current['temperature_2m'] is! num ||
            current['wind_speed_10m'] is! num) {
          throw const FormatException('Clima incompleto');
        }
        return Weather(
          (current['temperature_2m'] as num).toDouble(),
          (current['wind_speed_10m'] as num).toDouble(),
        );
      } catch (e) {
        if (attempt >= 3 ||
            (e is! TimeoutException && e is! http.ClientException)) {
          rethrow;
        }
        final wait = Completer<void>();
        final timer = Timer(Duration(seconds: attempt), wait.complete);
        await Future.any([wait.future, _closed.future]);
        timer.cancel();
      }
    }
    throw StateError('Servicio cerrado');
  }

  void dispose() {
    if (_closed.isCompleted) return;
    _closed.complete();
    _client.close();
  }
}
