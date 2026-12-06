import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  static const String redirectScheme = 'io.supabase.leaflens';
  static const String redirectHost = 'login-callback';

  static const String _defaultUrl = 'https://hkbmvvizomkxwikleiid.supabase.co';
  static const String _defaultAnonKey =
      'sb_publishable_QGipZvoFVgvBLE2TLJigEg_-dkx5kJW';
  static const String _buildSupabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String _buildSupabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );
  static const String _buildSupabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: '',
  );

  static String get url {
    return _readEnvValue('SUPABASE_URL', fallback: _defaultUrl);
  }

  static String get anonKey {
    return _readEnvValue('SUPABASE_ANON_KEY', fallback: _defaultAnonKey);
  }

  static String get publishableKey {
    return _readEnvValue('SUPABASE_PUBLISHABLE_KEY', fallback: '');
  }

  static String get redirectUri => '$redirectScheme://$redirectHost';

  static String get effectivePublishableKey =>
      publishableKey.isNotEmpty ? publishableKey : anonKey;

  static bool get isConfigured {
    final validUrl = url.isNotEmpty && url.startsWith('https://');
    final validKey = effectivePublishableKey.isNotEmpty;
    if (!validUrl || !validKey) return false;

    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return false;

    return true;
  }

  /// Returns true if the configured URL is the default placeholder or demo project.
  static bool get isDefaultPlaceholder => url == _defaultUrl;

  static String _readEnvValue(String key, {required String fallback}) {
    final buildValue = switch (key) {
      'SUPABASE_URL' => _buildSupabaseUrl,
      'SUPABASE_ANON_KEY' => _buildSupabaseAnonKey,
      'SUPABASE_PUBLISHABLE_KEY' => _buildSupabasePublishableKey,
      _ => '',
    };

    if (buildValue.isNotEmpty) {
      return buildValue;
    }

    try {
      final fromDotEnv = dotenv.env[key] ?? '';
      if (fromDotEnv.isNotEmpty) {
        return fromDotEnv;
      }
    } catch (_) {}

    return fallback;
  }
}
