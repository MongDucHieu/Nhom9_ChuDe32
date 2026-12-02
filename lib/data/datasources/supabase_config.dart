import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static Future<void> initialize() async {
    if (url.isEmpty && anonKey.isEmpty) return;
    if (!isConfigured) {
      throw StateError(
        'Configure both SUPABASE_URL and SUPABASE_ANON_KEY, or leave both empty.',
      );
    }

    final parsedUrl = Uri.tryParse(url);
    if (parsedUrl == null ||
        !parsedUrl.hasAuthority ||
        (parsedUrl.scheme != 'https' && parsedUrl.scheme != 'http')) {
      throw StateError('SUPABASE_URL must be a valid HTTP or HTTPS URL.');
    }
    await Supabase.initialize(url: url, publishableKey: anonKey);
  }

  static SupabaseClient get client {
    if (!isConfigured) {
      throw StateError('Supabase URL and anon key have not been configured.');
    }
    return Supabase.instance.client;
  }
}
