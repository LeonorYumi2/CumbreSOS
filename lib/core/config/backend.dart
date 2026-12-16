import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient createBackend() {
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_ANON_KEY');
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    throw StateError('Configura SUPABASE_URL con la URL HTTPS del proyecto.');
  }
  if (!key.startsWith('sb_publishable_')) {
    try {
      final parts = key.split('.');
      if (parts.length != 3 ||
          jsonDecode(
                utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
              )['role'] !=
              'anon') {
        throw const FormatException();
      }
    } catch (_) {
      throw StateError('Configura SUPABASE_ANON_KEY con una clave pública.');
    }
  }
  return SupabaseClient(url, key);
}
