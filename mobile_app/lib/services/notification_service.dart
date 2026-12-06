import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../app/routes/app_navigator.dart';
import '../app/routes/app_routes.dart';
import '../core/localization/locale_controller.dart';
import '../l10n/generated/app_localizations.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'crop_alerts';
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    final l10n = await _loadLocalizations();
    await _createNotificationChannel(l10n);

    debugPrint('✅ Notification service initialized');
  }

  Future<bool> requestNotificationPermission() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    final granted = await androidPlugin?.requestNotificationsPermission();

    debugPrint('🔔 Notification permission: $granted');

    return granted ?? false;
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('🔔 Notification tapped');

    final navigator = AppNavigator.navigatorKey.currentState;

    if (navigator == null) {
      debugPrint('❌ Navigator is not ready');
      return;
    }

    debugPrint('✅ Opening HomeScreen');

    navigator.pushNamed(AppRoutes.home);
  }

  Future<AppLocalizations> _loadLocalizations() {
    return AppLocalizations.delegate.load(
      Locale(LocaleController.instance.languageCode),
    );
  }

  Future<void> _createNotificationChannel(AppLocalizations l10n) async {
    final localizedChannel = AndroidNotificationChannel(
      _channelId,
      l10n.notificationChannelName,
      description: l10n.notificationChannelDescription,
      importance: Importance.high,
    );

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(localizedChannel);
  }

  NotificationDetails _notificationDetails(AppLocalizations l10n) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        l10n.notificationChannelName,
        channelDescription: l10n.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: 'ic_notification',
      ),
    );
  }

  Future<void> showDiseaseAlert({
    required String disease,
    required String severity,
    required double confidence,
  }) async {
    try {
      final l10n = await _loadLocalizations();
      await _notifications.show(
        id: 1,
        title: l10n.diseaseAlertTitle,
        body: l10n.diseaseAlertBody(disease, severity),
        notificationDetails: _notificationDetails(l10n),
      );

      debugPrint('✅ Disease notification sent');
    } catch (e) {
      debugPrint('❌ Disease notification failed: $e');
    }
  }

  Future<void> showWeatherRiskAlert({
    required String riskLevel,
    required int riskScore,
    required String advice,
  }) async {
    try {
      final l10n = await _loadLocalizations();
      await _notifications.show(
        id: 2,
        title: l10n.weatherAlertTitle,
        body: l10n.weatherAlertBody(riskLevel, riskScore, advice),
        notificationDetails: _notificationDetails(l10n),
      );

      debugPrint('✅ Weather notification sent');
    } catch (e) {
      debugPrint('❌ Weather notification failed: $e');
    }
  }

  Future<void> showTestNotification() async {
    try {
      final l10n = await _loadLocalizations();
      await _notifications.show(
        id: 100,
        title: l10n.testNotificationTitle,
        body: l10n.testNotificationBody,
        notificationDetails: _notificationDetails(l10n),
      );

      debugPrint('✅ Test notification sent');
    } catch (e) {
      debugPrint('❌ Test notification failed: $e');
    }
  }
}
