import 'dart:convert';

import 'package:flutter/material.dart';

import '../../app/routes/app_navigator.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/localization/l10n_extension.dart';
import '../../core/network/api_service.dart';
import '../../core/storage/token_storage.dart';
import '../../services/notification_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Request notification permission after the screen is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationService.instance.requestNotificationPermission();
    });

    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    final token = await TokenStorage.getToken();
    bool isAuthenticated = false;
    bool isAdmin = false;

    if (token != null && token.isNotEmpty) {
      try {
        final response = await ApiService.getProfile();
        if (response.statusCode == 200) {
          isAuthenticated = true;
          try {
            final data = jsonDecode(response.body);
            final role = data['role'] as String?;
            if (role != null) {
              await TokenStorage.saveToken(token, role: role);
              isAdmin = (role == 'admin');
            }
          } catch (_) {}
        } else {
          await TokenStorage.clearToken();
        }
      } catch (_) {
        // If network error occurs during splash, retain token & check cached role
        isAuthenticated = true;
        isAdmin = await TokenStorage.isAdmin();
      }
    }

    // Minimum splash duration: 700 milliseconds
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    if (!isAuthenticated) {
      await AppNavigator.replaceNamed(context, AppRoutes.onboarding);
    } else if (isAdmin) {
      await AppNavigator.replaceNamed(context, AppRoutes.adminDashboard);
    } else {
      await AppNavigator.replaceNamed(context, AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.eco, size: 96, color: AppColors.onPrimary),

              const SizedBox(height: 20),

              Text(
                context.l10n.appSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onPrimary,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                context.l10n.diseaseDetection,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.onPrimary),
              ),

              const SizedBox(height: 30),

              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.onPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
