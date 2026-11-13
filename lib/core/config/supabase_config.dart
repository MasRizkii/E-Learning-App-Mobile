import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  SupabaseConfig._();

  // Supabase Project Credentials
  // Can be overridden via --dart-define=SUPABASE_URL=... and --dart-define=SUPABASE_ANON_KEY=...
  // URL dan publishable key aman berada pada aplikasi klien. Kunci rahasia
  // (service-role, Gemini, dsb.) tetap hanya boleh berada di backend.
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://izqdvgumypksasksezkc.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_RJZPNWRF7aCjdRcKUQthTA_qzeOEeoW',
  );

  static bool _isInitialized = false;
  static bool get isInitialized => _isInitialized;
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static SupabaseClient? get client {
    if (!_isInitialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Safely initializes Supabase if possible without throwing fatal errors
  static Future<void> initialize() async {
    if (_isInitialized || !isConfigured) return;

    try {
      await Supabase.initialize(
        url: url,
        // ignore: deprecated_member_use
        anonKey: anonKey,
        debug: kDebugMode,
      );
      _isInitialized = true;
      debugPrint('Supabase initialized successfully.');
    } catch (e) {
      debugPrint('Supabase initialization skipped/fallback: $e');
      _isInitialized = false;
    }
  }
}
