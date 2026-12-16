enum Role { andinista, rescatista }

enum SensorSource { real, simulated }

enum AlertState { idle, countdown, cancelled, confirmed }

class GeoPoint {
  const GeoPoint(this.latitude, this.longitude, this.accuracy);
  final double latitude, longitude, accuracy;
}

class Weather {
  const Weather(this.temperature, this.windSpeed);
  final double temperature, windSpeed;
}

class ChatMessage {
  const ChatMessage(this.id, this.sender, this.body, this.createdAt);
  final String id, sender, body;
  final DateTime createdAt;
}

class FallEvent {
  const FallEvent(
    this.id,
    this.status,
    this.source,
    this.latitude,
    this.longitude,
    this.createdAt,
  );
  final String id, status;
  final SensorSource source;
  final double? latitude, longitude;
  final DateTime createdAt;
}
