// ============================================================
// providers/notification_provider.dart
// ============================================================

import 'package:flutter/material.dart';
import '../models/notification_model.dart';

class NotificationProvider with ChangeNotifier {
  final List<NotificationModel> _notifications = [
    // Sample data — replace with Firestore stream in production
    NotificationModel(
      id: '1',
      title: 'تم قبول طلبك',
      body: 'السائق أحمد في طريقه إليك، سيصل خلال 15 دقيقة.',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      type: 'order_update',
    ),
    NotificationModel(
      id: '2',
      title: 'عرض حصري!',
      body: 'احصل على خصم 20% على طلبك القادم باستخدام الكود SIQAYAH20.',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      type: 'promo',
    ),
    NotificationModel(
      id: '3',
      title: 'تم تسليم طلبك',
      body: 'تم تسليم طلب المياه بنجاح. شكراً لثقتك بنا!',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      type: 'order_update',
    ),
  ];

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }
}
