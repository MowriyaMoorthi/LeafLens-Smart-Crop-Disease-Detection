import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/l10n_extension.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _service = NotificationService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final notifications = await _service.fetchNotifications();
      if (mounted) {
        setState(() {
          _notifications = notifications;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = context.l10n.notificationLoadError;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _markAllAsRead() async {
    setState(() => _isLoading = true);
    try {
      await _service.markAllAsRead();
      if (mounted) {
        setState(() {
          _notifications = _notifications
              .map(
                (notification) => NotificationModel(
                  id: notification.id,
                  title: notification.title,
                  message: notification.message,
                  notificationType: notification.notificationType,
                  isRead: true,
                  createdAt: notification.createdAt,
                  updatedAt: notification.updatedAt,
                ),
              )
              .toList();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = context.l10n.notificationMarkReadError;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteNotification(NotificationModel notification) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteNotificationConfirmTitle),
        content: Text(context.l10n.deleteNotificationConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _service.deleteNotification(notification.id);
      if (mounted) {
        setState(() {
          _notifications.removeWhere((item) => item.id == notification.id);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage = context.l10n.notificationDeleteError,
        );
      }
    }
  }

  Future<void> _clearAllNotifications() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.clearNotificationsConfirmTitle),
        content: Text(context.l10n.clearNotificationsConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.clearAll),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _service.clearAllNotifications();
      if (mounted) {
        setState(() => _notifications.clear());
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = context.l10n.notificationClearError);
      }
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'disease_detection':
        return Icons.bug_report;
      case 'weather_alert':
        return Icons.cloud_outlined;
      case 'nutrient_advisory':
        return Icons.eco;
      case 'farm_reminder':
        return Icons.local_florist;
      default:
        return Icons.notifications_active;
    }
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year} • '
        '${localDate.hour.toString().padLeft(2, '0')}: '
        '${localDate.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: notification.isRead
            ? Theme.of(context).cardColor
            : AppColors.primary.withValues(alpha: 0.08),
        child: InkWell(
          onTap: () => AppNavigator.pushNamed(
            context,
            AppRoutes.notificationDetail,
            arguments: notification,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _typeIcon(notification.notificationType),
                    color: AppColors.primary,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _formatDate(notification.createdAt),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  onPressed: () => _deleteNotification(notification),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  tooltip: context.l10n.deleteNotification,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notificationsTitle),
        actions: [
          if (_notifications.any((notification) => !notification.isRead))
            TextButton.icon(
              onPressed: _isLoading ? null : _markAllAsRead,
              icon: const Icon(Icons.done_all),
              label: Text(context.l10n.markAllReadAction),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(_errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadNotifications,
                        icon: const Icon(Icons.refresh),
                        label: Text(context.l10n.retry),
                      ),
                    ],
                  ),
                ),
              )
            : _notifications.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.notifications_none,
                        size: 56,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.noNotifications,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.l10n.allCaughtUp,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_notifications.any((item) => !item.isRead))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        context.l10n.unreadNotifications(
                          _notifications.where((item) => !item.isRead).length,
                        ),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  for (final notification in _notifications)
                    _buildNotificationCard(notification),
                  if (_notifications.isNotEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _clearAllNotifications,
                        icon: const Icon(Icons.delete_sweep_outlined),
                        label: Text(context.l10n.clearAllNotifications),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
