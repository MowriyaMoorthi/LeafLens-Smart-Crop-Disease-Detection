import 'dart:convert';

import '../../../core/network/api_service.dart';
import '../models/notification_model.dart';

class NotificationService {
  Future<List<NotificationModel>> fetchNotifications() async {
    final response = await ApiService.getNotifications();

    if (response.statusCode != 200) {
      throw NotificationServiceException(
        'Unable to load notifications (${response.statusCode}).',
      );
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .whereType<Map<String, dynamic>>()
        .map(NotificationModel.fromJson)
        .toList();
  }

  Future<NotificationModel> fetchNotification(String notificationId) async {
    final response = await ApiService.getNotification(notificationId);

    if (response.statusCode != 200) {
      throw NotificationServiceException(
        'Unable to load notification (${response.statusCode}).',
      );
    }

    return NotificationModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> markAsRead(String notificationId) async {
    final response = await ApiService.markNotificationAsRead(notificationId);
    if (response.statusCode != 200) {
      throw NotificationServiceException(
        'Unable to mark notification as read (${response.statusCode}).',
      );
    }
  }

  Future<void> markAllAsRead() async {
    final response = await ApiService.markAllNotificationsAsRead();
    if (response.statusCode != 204) {
      throw NotificationServiceException(
        'Unable to mark all notifications as read (${response.statusCode}).',
      );
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    final response = await ApiService.deleteNotification(notificationId);
    if (response.statusCode != 204) {
      throw NotificationServiceException(
        'Unable to delete notification (${response.statusCode}).',
      );
    }
  }

  Future<void> clearAllNotifications() async {
    final response = await ApiService.clearAllNotifications();
    if (response.statusCode != 204) {
      throw NotificationServiceException(
        'Unable to clear notifications (${response.statusCode}).',
      );
    }
  }
}

class NotificationServiceException implements Exception {
  const NotificationServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
