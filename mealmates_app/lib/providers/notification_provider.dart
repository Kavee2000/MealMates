import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;
  String? _currentUserId;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Clear cache when user changes
  void clearCache() {
    _notifications.clear();
    _error = null;
    _currentUserId = null;
    notifyListeners();
  }

  Future<void> loadNotifications(String userId) async {
    // Prevent multiple simultaneous loads
    if (_isLoading) {
      return;
    }

    // Clear cache if loading for a different user
    if (_currentUserId != null && _currentUserId != userId) {
      clearCache();
    }
    _currentUserId = userId;

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(const Duration(seconds: 15));

      _notifications = querySnapshot.docs
          .map((doc) {
            try {
              final notification = NotificationModel.fromFirestore(doc);
              return notification;
            } catch (e) {
              return null;
            }
          })
          .where((notification) => notification != null)
          .cast<NotificationModel>()
          .toList();

      // Clear any previous errors on successful load
      _error = null;
    } catch (e) {
      _error = e.toString();
      // Keep existing notifications if there's an error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });

      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
        notifyListeners();
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      final unreadNotifications = _notifications.where(
        (n) => !n.isRead && n.userId == userId,
      );

      for (final notification in unreadNotifications) {
        final docRef = _firestore
            .collection('notifications')
            .doc(notification.id);
        batch.update(docRef, {
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      for (int i = 0; i < _notifications.length; i++) {
        if (!_notifications[i].isRead && _notifications[i].userId == userId) {
          _notifications[i] = _notifications[i].copyWith(
            isRead: true,
            readAt: DateTime.now(),
          );
        }
      }
      notifyListeners();
    } catch (e) {
      // Error handling - could be logged to analytics service in production
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();

      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> clearAllNotifications(String userId) async {
    try {
      final batch = _firestore.batch();

      for (final notification in _notifications) {
        if (notification.userId == userId) {
          final docRef = _firestore
              .collection('notifications')
              .doc(notification.id);
          batch.delete(docRef);
        }
      }

      await batch.commit();
      _notifications.removeWhere((n) => n.userId == userId);
      notifyListeners();
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> createNotification({
    required String userId,
    required String type,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final docRef = await _firestore.collection('notifications').add({
        'userId': userId,
        'type': type,
        'title': title,
        'body': body,
        'data': data ?? {},
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final notification = NotificationModel(
        id: docRef.id,
        userId: userId,
        type: type,
        title: title,
        body: body,
        data: data ?? {},
        isRead: false,
        createdAt: DateTime.now(),
      );

      _notifications.insert(0, notification);
      notifyListeners();
    } catch (e) {
      // Handle error silently
    }
  }

  // Refresh notifications manually
  Future<void> refreshNotifications(String userId) async {
    await loadNotifications(userId);
  }
}
