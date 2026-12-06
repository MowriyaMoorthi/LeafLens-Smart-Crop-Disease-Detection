import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

class SupabaseAuthService {
  static SupabaseClient get client => Supabase.instance.client;

  static Map<String, String> _debugConfigState() {
    return {
      'supabaseUrl': SupabaseConfig.url,
      'redirectUri': SupabaseConfig.redirectUri,
      'publishableKeyConfigured':
          SupabaseConfig.effectivePublishableKey.isNotEmpty ? 'yes' : 'no',
      'isConfigured': SupabaseConfig.isConfigured ? 'yes' : 'no',
    };
  }

  static Future<Map<String, String>> signInWithGoogle() async {
    debugPrint(
      'SupabaseAuthService.signInWithGoogle start: ${_debugConfigState()}',
    );

    if (!SupabaseConfig.isConfigured) {
      throw StateError(
        'Supabase is not configured. Set SUPABASE_URL and either SUPABASE_PUBLISHABLE_KEY or SUPABASE_ANON_KEY before using Google sign-in.',
      );
    }

    try {
      // Pre-check host lookup to fail fast with friendly diagnostic rather than infinite loop
      final host = Uri.tryParse(SupabaseConfig.url)?.host;
      if (host != null && host.isNotEmpty) {
        try {
          final addresses = await InternetAddress.lookup(host)
              .timeout(const Duration(seconds: 4));
          if (addresses.isEmpty) {
            throw const SocketException('No IP address found for host');
          }
        } on SocketException {
          throw StateError(
            'Cannot reach Supabase host ($host). Please check your internet connection or verify your Supabase project status in the Supabase Dashboard.',
          );
        }
      }

      debugPrint(
        'Launching Google OAuth with redirectTo=${SupabaseConfig.redirectUri}',
      );

      final launched = await client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: SupabaseConfig.redirectUri,
        authScreenLaunchMode: LaunchMode.platformDefault,
        scopes: 'openid email profile',
      );

      debugPrint('Google OAuth launch result: $launched');

      if (!launched) {
        throw StateError('Google sign-in could not be launched.');
      }

      // Max timeout of 60 seconds bounded polling
      final deadline = DateTime.now().add(const Duration(seconds: 60));
      Session? session;

      while (DateTime.now().isBefore(deadline)) {
        final currentSession = client.auth.currentSession;
        debugPrint('Polling currentSession: ${currentSession != null}');

        if (currentSession != null) {
          session = currentSession;
          break;
        }

        await Future<void>.delayed(const Duration(seconds: 1));
      }

      final user = session?.user;
      final accessToken = session?.accessToken;
      final email = user?.email?.trim();

      debugPrint(
        'OAuth session result: userPresent=${user != null}, emailPresent=${email != null && email.isNotEmpty}, tokenPresent=${accessToken != null && accessToken.trim().isNotEmpty}',
      );

      if (user == null || email == null || email.isEmpty) {
        throw StateError(
          'Google sign-in was cancelled or no session was returned. Check the Supabase redirect URL and app callback configuration.',
        );
      }

      if (accessToken == null || accessToken.trim().isEmpty) {
        throw StateError(
          'Google sign-in did not return a valid access token. Try signing in again.',
        );
      }

      return {'email': email, 'access_token': accessToken.trim()};
    } catch (error, stackTrace) {
      debugPrint('SupabaseAuthService.signInWithGoogle failed: $error');
      debugPrint('SupabaseAuthService.signInWithGoogle trace: $stackTrace');
      rethrow;
    }
  }
}
