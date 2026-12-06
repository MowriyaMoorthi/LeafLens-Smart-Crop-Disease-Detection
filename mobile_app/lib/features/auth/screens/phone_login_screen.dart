import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';
import '../../../core/storage/token_storage.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _isSendingOtp = false;
  bool _isVerifyingOtp = false;
  bool _isCompletingLogin = false;
  bool _otpSent = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String? _normalizePhoneNumber(String rawPhone) {
    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');

    if (digits.length < 10 || digits.length > 15) {
      return null;
    }

    if (digits.length == 10) {
      return '+91$digits';
    }

    if (digits.startsWith('91') && digits.length == 12) {
      return '+$digits';
    }

    if (digits.startsWith('0')) {
      return '+91${digits.substring(1)}';
    }

    return '+$digits';
  }

  Future<void> _continueWithPhone() async {
    final String rawPhone = _phoneController.text.trim();
    final String? phone = _normalizePhoneNumber(rawPhone);
    final scaffoldMessenger = ScaffoldMessenger.maybeOf(context);

    if (phone == null) {
      _showMessage('Enter a valid phone number (example: 9876543210).');
      return;
    }

    if (_isSendingOtp || _isCompletingLogin) return;
    final l10n = context.l10n;

    setState(() {
      _isSendingOtp = true;
      _otpSent = false;
      _otpController.clear();
      _isVerifyingOtp = false;
      _isCompletingLogin = false;
    });

    try {
      final response = await ApiService.requestOtp(phone: phone);

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          _otpSent = true;
        });
        scaffoldMessenger?.showSnackBar(
          SnackBar(
            content: Text(
              l10n.codeSent,
            ),
          ),
        );
        return;
      }

      String message = l10n.otpSendFailed;

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
          message = l10n.otpSendFailed;
        }
      } catch (_) {}

      scaffoldMessenger?.showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      debugPrint('Send OTP error: $e');
      scaffoldMessenger?.showSnackBar(
        SnackBar(
          content: Text(l10n.somethingWentWrong),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSendingOtp = false;
        });
      }
    }
  }

  Future<void> _verifyOtp() async {
    final l10n = context.l10n;
    final String rawPhone = _phoneController.text.trim();
    final String? phone = _normalizePhoneNumber(rawPhone);
    final String otp = _otpController.text.trim();
    final scaffoldMessenger = ScaffoldMessenger.maybeOf(context);

    if (phone == null) {
      _showMessage(l10n.invalidPhoneNumber);
      return;
    }

    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      _showMessage(l10n.enterSixDigitOtp);
      return;
    }

    if (_isVerifyingOtp || _isCompletingLogin) return;

    setState(() {
      _isVerifyingOtp = true;
      _isCompletingLogin = true;
    });

    try {
      final response = await ApiService.verifyOtp(phone: phone, otp: otp);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final accessToken = decoded['access_token'];

        if (accessToken == null || accessToken.toString().isEmpty) {
          scaffoldMessenger?.showSnackBar(
            SnackBar(
            content: Text(l10n.invalidBackendToken),
            ),
          );
          return;
        }

        await TokenStorage.saveToken(accessToken.toString());

        if (!mounted) return;
        await AppNavigator.replaceNamed(context, AppRoutes.home);
        return;
      }

      String message = l10n.otpVerificationFailed;

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
          message = l10n.otpVerificationFailed;
        }
      } catch (_) {}

      scaffoldMessenger?.showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      debugPrint('Verify OTP error: $e');
      scaffoldMessenger?.showSnackBar(
        SnackBar(content: Text(l10n.verificationFailed)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isVerifyingOtp = false;
          _isCompletingLogin = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool otpSent = _otpSent;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.phoneLoginTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),

              Icon(
                Icons.phone_android_rounded,
                size: 72,
                color: theme.colorScheme.primary,
              ),

              const SizedBox(height: 24),

              Text(
                context.l10n.phoneLoginTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                context.l10n.enterPhoneNumber,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 15,
                enabled: !otpSent && !_isSendingOtp && !_isCompletingLogin,
                decoration: InputDecoration(
                  labelText: context.l10n.mobileNumber,
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _isSendingOtp || _isCompletingLogin
                      ? null
                      : _continueWithPhone,
                  child: _isSendingOtp
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(otpSent ? context.l10n.resendCode : context.l10n.sendOtp),
                ),
              ),

              if (otpSent) ...[
                const SizedBox(height: 28),

                Text(
                  context.l10n.enterSixDigitOtp,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  enabled: !_isVerifyingOtp && !_isCompletingLogin,
                  decoration: InputDecoration(
                    labelText: context.l10n.verifyOtp,
                    hintText: context.l10n.otpSmsHint,
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _isVerifyingOtp || _isCompletingLogin
                        ? null
                        : _verifyOtp,
                    child: _isVerifyingOtp || _isCompletingLogin
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(context.l10n.verifyOtp),
                  ),
                ),
              ],

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
