import 'dart:convert';

import 'package:cumbre_sos/models/session.dart';
import 'package:cumbre_sos/services/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const point = GeoPoint(-0.2, -78.5, 5);
  const weatherResponse = {
    'current': {'temperature_2m': 12.5, 'wind_speed_10m': 8.0},
  };

  test(
    'retries a transient weather API error and returns the next response',
    () async {
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        if (requests == 1) {
          return http.Response('temporarily unavailable', 503);
        }
        return http.Response(jsonEncode(weatherResponse), 200);
      });
      final service = WeatherService(client: client);
      addTearDown(service.dispose);

      final weather = await service.fetch(point);

      expect(requests, 2);
      expect(weather.temperature, 12.5);
      expect(weather.windSpeed, 8.0);
    },
  );

  test('returns an error when the weather API response is invalid', () async {
    final client = MockClient(
      (_) async => http.Response(jsonEncode({'current': {}}), 200),
    );
    final service = WeatherService(client: client);
    addTearDown(service.dispose);

    await expectLater(service.fetch(point), throwsFormatException);
  });
}
