import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/session.dart';
import '../core/config/backend.dart';

abstract interface class SessionRepository {
  Stream<List<GeoPoint>> get positions;
  Stream<List<ChatMessage>> get messages;
  Stream<List<FallEvent>> get events;
  Future<void> savePosition(GeoPoint point);
  Future<void> send(String sender, String body);
  Future<void> saveEvent(FallEvent event);
  Future<void> close();
}

class SupabaseSessionRepository implements SessionRepository {
  final SupabaseClient _client = createBackend();

  Stream<List<T>> _watch<T>(
    String table,
    T Function(Map<String, dynamic>) parse,
  ) => _client
      .from(table)
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
      .limit(500)
      .map((rows) => rows.reversed.map(parse).toList(growable: false));

  @override
  Stream<List<GeoPoint>> get positions => _watch(
    'positions',
    (r) => GeoPoint(
      (r['latitude'] as num).toDouble(),
      (r['longitude'] as num).toDouble(),
      (r['accuracy'] as num).toDouble(),
    ),
  );
  @override
  Stream<List<ChatMessage>> get messages => _watch(
    'messages',
    (r) => ChatMessage(
      r['id'].toString(),
      r['sender'] as String,
      r['body'] as String,
      DateTime.parse(r['created_at'] as String),
    ),
  );
  @override
  Stream<List<FallEvent>> get events => _watch(
    'fall_events',
    (r) => FallEvent(
      r['id'] as String,
      r['status'] as String,
      SensorSource.values.byName(r['source'] as String),
      (r['latitude'] as num?)?.toDouble(),
      (r['longitude'] as num?)?.toDouble(),
      DateTime.parse(r['created_at'] as String),
    ),
  );

  Future<void> _insert(String table, Map<String, dynamic> data) async {
    await _client.from(table).insert(data).timeout(const Duration(seconds: 10));
  }

  @override
  Future<void> savePosition(GeoPoint point) => _insert('positions', {
    'latitude': point.latitude,
    'longitude': point.longitude,
    'accuracy': point.accuracy,
  });
  @override
  Future<void> send(String sender, String body) =>
      _insert('messages', {'sender': sender, 'body': body});
  @override
  Future<void> saveEvent(FallEvent event) => _insert('fall_events', {
    'id': event.id,
    'source': event.source.name,
    'status': event.status,
    'latitude': event.latitude,
    'longitude': event.longitude,
    'created_at': event.createdAt.toUtc().toIso8601String(),
  });
  @override
  Future<void> close() async {
    await _client.dispose();
  }
}
