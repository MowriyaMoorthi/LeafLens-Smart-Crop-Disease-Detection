import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/network/api_service.dart';
import '../../../core/storage/token_storage.dart';

class EmailOtpLoginScreen extends StatefulWidget {
  const EmailOtpLoginScreen({super.key});

  @override
  State<EmailOtpLoginScreen> createState() => _EmailOtpLoginScreenState();
}

class _EmailOtpLoginScreenState extends State<EmailOtpLoginScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  bool _codeSent = false;
  bool _isLoading = false;
  bool _isCompletingLogin = false;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      authState,
    ) {
      if (authState.event == AuthChangeEvent.signedIn &&
          authState.session != null) {
        _completeLogin(authState.session!);
      }
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendCode() async {
    final email = _emailController.text.trim().toLowerCase();
    if (!email.contains('@') || email.endsWith('@')) {
      _showMessage('Enter a valid email address.');
      return;
    }
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
        emailRedirectTo: SupabaseConfig.redirectUri,
      );
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _codeController.clear();
      });
      _showMessage(
        'Check your email and tap the confirmation link to sign in.',
      );
    } on AuthException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage('Could not send the email code: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyCode() async {
    final email = _emailController.text.trim().toLowerCase();
    final code = _codeController.text.trim();
    if (code.length < 6) {
      _showMessage('Enter the code from your email.');
      return;
    }
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      AuthResponse? authResponse;
      AuthException? verificationError;

      for (final type in [OtpType.signup, OtpType.email]) {
        try {
          authResponse = await Supabase.instance.client.auth.verifyOTP(
            email: email,
            token: code,
            type: type,
          );
          break;
        } on AuthException catch (error) {
          verificationError = error;
        }
      }

      if (authResponse == null) {
        throw verificationError ??
            StateError('Email code could not be verified.');
      }

      final session = authResponse.session;
      if (session == null) {
        throw StateError('Email verification did not return a session.');
      }
      await _completeLogin(session);
    } on AuthException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage('Email sign-in failed: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _completeLogin(Session session) async {
    if (_isCompletingLogin) return;
    final l10n = context.l10n;
    _isCompletingLogin = true;
    if (mounted) setState(() => _isLoading = true);

    try {
      final accessToken = session.accessToken;
      final verifiedEmail = session.user.email?.trim();
      if (accessToken.isEmpty ||
          verifiedEmail == null ||
          verifiedEmail.isEmpty) {
        throw StateError('Email verification did not return a valid session.');
      }

      final response = await ApiService.supabaseLogin(
        accessToken: accessToken,
        email: verifiedEmail,
      );

      if (response.statusCode != 200) {
        String message = l10n.somethingWentWrong;
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
            message = l10n.somethingWentWrong;
          }
        } on FormatException {
          message = l10n.somethingWentWrong;
        }
        throw StateError(message);
      }

      final decoded = jsonDecode(response.body);
      final appToken = decoded is Map<String, dynamic>
          ? decoded['access_token']
          : null;
      if (appToken is! String || appToken.isEmpty) {
        throw StateError('Backend did not return an app access token.');
      }

      await TokenStorage.saveToken(appToken);
      if (!mounted) return;
      await AppNavigator.replaceNamed(context, AppRoutes.home);
    } catch (error) {
      _showMessage(l10n.somethingWentWrong);
    } finally {
      _isCompletingLogin = false;
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.emailCodeLoginTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.email_outlined, size: 72, color: Colors.green),
              const SizedBox(height: 24),
              TextField(
                controller: _emailController,
                enabled: !_codeSent && !_isLoading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: context.l10n.email,
                  hintText: context.l10n.emailExampleHint,
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isLoading ? null : _sendCode,
                child: _isLoading && !_codeSent
                    ? const CircularProgressIndicator()
                    : Text(
                        _codeSent
                            ? context.l10n.resendConfirmationEmail
                            : context.l10n.sendEmail,
                      ),
              ),
              if (_codeSent) ...[
                const SizedBox(height: 24),
                Text(
                  context.l10n.confirmEmailInstructions,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 12),
                TextField(
                  controller: _codeController,
                  enabled: !_isLoading,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: 8,
                  decoration: InputDecoration(
                    labelText: context.l10n.emailCode,
                    hintText: context.l10n.enterEmailCodeHint,
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _isLoading ? null : _verifyCode,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(context.l10n.useEmailCodeInstead),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
