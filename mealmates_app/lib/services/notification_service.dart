// =============================================================================
// NOTIFICATION SERVICE - PUSH AND LOCAL NOTIFICATIONS
// =============================================================================
// This service handles all notification functionality including push notifications,
// local notifications, and notification management for the MealMates app.
//
// KEY FEATURES:
// - Firebase Cloud Messaging integration
// - Local notification display
// - Notification permission handling
// - Background message processing
// - Notification navigation routing
// - Topic subscription management
//
// NOTIFICATION TYPES:
// - Donation requests
// - Match status updates
// - Chat messages
// - Donation expiry alerts
// - New nearby donations
// - Feedback requests
// - Advertisement notifications
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Notification titles: Lines 282, 299, 316, etc. (change notification text)
// - Notification bodies: Lines 283, 300, 317, etc. (change notification content)
// - Channel names: Line 119 (change 'mealmates_channel' to different name)
// - Notification types: Lines 154-218 (add/remove notification types)
// - Timeout values: Lines 30, 35 (change notification timeouts)
// =============================================================================

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart'; // Added for GlobalKey
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    try {
      // Request permission for iOS
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(alert: true, badge: true, sound: true);

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      } else {}

      // Initialize local notifications
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
          );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Handle background messages
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification taps when app is opened from notification
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Get FCM token
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        // TODO: Send token to server
      }

      // Handle token refresh
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        // TODO: Send new token to server
      });
    } catch (e) {}
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    // Show local notification
    await _showLocalNotification(
      title: message.notification?.title ?? 'New Message',
      body: message.notification?.body ?? '',
      payload: message.data.toString(),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    // TODO: Navigate to appropriate screen based on message data
    _handleNotificationNavigation(message.data);
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Parse payload and navigate
    if (response.payload != null) {
      try {
        // Simple payload parsing - in production, use proper JSON parsing
        final data = _parseNotificationPayload(response.payload!);
        _handleNotificationNavigation(data);
      } catch (e) {}
    }
  }

  Map<String, dynamic> _parseNotificationPayload(String payload) {
    // Simple parsing - in production, use proper JSON parsing
    final Map<String, dynamic> data = {};
    final pairs = payload.replaceAll('{', '').replaceAll('}', '').split(',');

    for (final pair in pairs) {
      final keyValue = pair.split(':');
      if (keyValue.length == 2) {
        final key = keyValue[0].trim().replaceAll('"', '');
        final value = keyValue[1].trim().replaceAll('"', '');
        data[key] = value;
      }
    }

    return data;
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails
    androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'mealmates_channel', // VIVA TIP: CHANGE THIS - Channel name (can change to 'foodshare_channel', etc.)
      'MealMates Notifications', // VIVA TIP: CHANGE THIS - Channel title (can change to 'FoodShare Notifications', etc.)
      channelDescription:
          'Notifications for MealMates app', // VIVA TIP: CHANGE THIS - Channel description
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    // Implement navigation based on notification type
    final type = data['type'];
    final navigatorKey = GlobalKey<NavigatorState>();

    switch (type) {
      case 'donation_request':
        // Navigate to matches screen
        navigatorKey.currentState?.pushNamed('/matches');
        break;
      case 'match_status':
        // Navigate to match details
        final matchId = data['matchId'];
        if (matchId != null) {
          navigatorKey.currentState?.pushNamed(
            '/match-details',
            arguments: matchId,
          );
        }
        break;
      case 'chat_message':
        // Navigate to chat room
        final chatRoomId = data['chatRoomId'];
        final recipientId = data['recipientId'];
        if (chatRoomId != null && recipientId != null) {
          navigatorKey.currentState?.pushNamed(
            '/chat-room',
            arguments: {'chatRoomId': chatRoomId, 'recipientId': recipientId},
          );
        }
        break;
      case 'donation_expiry':
        // Navigate to donation details
        final donationId = data['donationId'];
        if (donationId != null) {
          navigatorKey.currentState?.pushNamed(
            '/donation-details',
            arguments: donationId,
          );
        }
        break;
      case 'new_donation_nearby':
        // Navigate to find food screen
        navigatorKey.currentState?.pushNamed('/find-food');
        break;
      case 'feedback_request':
        // Navigate to feedback screen
        final matchId = data['matchId'];
        final feedbackType = data['feedbackType'];
        if (matchId != null && feedbackType != null) {
          navigatorKey.currentState?.pushNamed(
            '/feedback',
            arguments: {'matchId': matchId, 'feedbackType': feedbackType},
          );
        }
        break;
      case 'advertisement_created':
        // Navigate to advertisement details
        final advertisementId = data['advertisementId'];
        if (advertisementId != null) {
          navigatorKey.currentState?.pushNamed(
            '/advertisement-details',
            arguments: advertisementId,
          );
        }
        break;
      default:
        // Navigate to notifications screen for unknown types
        navigatorKey.currentState?.pushNamed('/notifications');
        break;
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
  }

  Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  Future<void> deleteToken() async {
    await _firebaseMessaging.deleteToken();
  }

  // Create notification in Firestore
  Future<void> createNotification({
    required String userId,
    required String type,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('notifications').add({
        'userId': userId,
        'type': type,
        'title': title,
        'body': body,
        'data': data ?? {},
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {}
  }

  // Send notification to specific user (requires server implementation)
  Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    // This would typically be done through a server
    // For now, we'll just show a local notification
    await _showLocalNotification(
      title: title,
      body: body,
      payload: data?.toString(),
    );
  }

  // Send notification for donation request
  Future<void> sendDonationRequestNotification({
    required String donorId,
    required String recipientName,
    required String foodName,
  }) async {
    await sendNotificationToUser(
      userId: donorId,
      title: 'New Donation Request',
      body: '$recipientName requested your $foodName donation',
      data: {
        'type': 'donation_request',
        'recipientName': recipientName,
        'foodName': foodName,
      },
    );
  }

  // Send notification for match status update
  Future<void> sendMatchStatusNotification({
    required String recipientId,
    required String donorName,
    required String status,
    required String foodName,
  }) async {
    String title = 'Request $status';
    String body = '$donorName has $status your request for $foodName';

    await sendNotificationToUser(
      userId: recipientId,
      title: title,
      body: body,
      data: {
        'type': 'match_status',
        'donorName': donorName,
        'status': status,
        'foodName': foodName,
      },
    );
  }

  // Send notification for chat message
  Future<void> sendChatMessageNotification({
    required String recipientId,
    required String senderName,
    required String message,
  }) async {
    await sendNotificationToUser(
      userId: recipientId,
      title: 'New message from $senderName',
      body: message,
      data: {
        'type': 'chat_message',
        'senderName': senderName,
        'message': message,
      },
    );
  }

  // Send notification for donation expiry
  Future<void> sendDonationExpiryNotification({
    required String donorId,
    required String foodName,
    required String donationId,
  }) async {
    await sendNotificationToUser(
      userId: donorId,
      title: 'Donation Expiring Soon',
      body:
          'Your $foodName donation will expire in 2 hours. Consider extending it!',
      data: {
        'type': 'donation_expiry',
        'donationId': donationId,
        'foodName': foodName,
      },
    );
  }

  // Send notification for new donation nearby
  Future<void> sendNearbyDonationNotification({
    required String recipientId,
    required String foodName,
    required double distance,
  }) async {
    await sendNotificationToUser(
      userId: recipientId,
      title: 'New Donation Nearby!',
      body: '$foodName available ${distance.toStringAsFixed(1)}km away',
      data: {
        'type': 'new_donation_nearby',
        'foodName': foodName,
        'distance': distance.toString(),
      },
    );
  }

  // Send notification for feedback request
  Future<void> sendFeedbackRequestNotification({
    required String userId,
    required String matchId,
    required String foodName,
    required String feedbackType,
  }) async {
    final title = feedbackType == 'recipient_to_donor'
        ? 'Rate Your Donor'
        : 'Rate Your Recipient';

    await sendNotificationToUser(
      userId: userId,
      title: title,
      body: 'How was your experience with $foodName? Share your feedback!',
      data: {
        'type': 'feedback_request',
        'matchId': matchId,
        'foodName': foodName,
        'feedbackType': feedbackType,
      },
    );
  }

  // Send notification for advertisement creation
  Future<void> sendAdvertisementCreatedNotification({
    required String donorId,
    required String advertisementTitle,
    required String advertisementId,
  }) async {
    await sendNotificationToUser(
      userId: donorId,
      title: 'Advertisement Created!',
      body:
          'Your "$advertisementTitle" ad is now live and visible to recipients',
      data: {
        'type': 'advertisement_created',
        'advertisementId': advertisementId,
        'advertisementTitle': advertisementTitle,
      },
    );
  }

  // Send notification for advertisement contact
  Future<void> sendAdvertisementContactNotification({
    required String donorId,
    required String recipientName,
    required String advertisementTitle,
  }) async {
    await sendNotificationToUser(
      userId: donorId,
      title: 'New Advertisement Inquiry',
      body: '$recipientName is interested in your "$advertisementTitle" ad',
      data: {
        'type': 'advertisement_contact',
        'recipientName': recipientName,
        'advertisementTitle': advertisementTitle,
      },
    );
  }

  // Send notification for delivery status
  Future<void> sendDeliveryStatusNotification({
    required String recipientId,
    required String donorName,
    required String status,
    required String foodName,
  }) async {
    String title = 'Delivery Update';
    String body = '';

    switch (status) {
      case 'arranged':
        body = '$donorName has arranged delivery for your $foodName';
        break;
      case 'in_transit':
        body = 'Your $foodName is on its way!';
        break;
      case 'delivered':
        body = 'Your $foodName has been delivered! Enjoy!';
        break;
      default:
        body = 'Delivery status updated for your $foodName';
    }

    await sendNotificationToUser(
      userId: recipientId,
      title: title,
      body: body,
      data: {
        'type': 'delivery_status',
        'donorName': donorName,
        'status': status,
        'foodName': foodName,
      },
    );
  }

  // Send notification for community milestone
  Future<void> sendCommunityMilestoneNotification({
    required String userId,
    required String milestone,
    required String achievement,
  }) async {
    await sendNotificationToUser(
      userId: userId,
      title: '🎉 Community Milestone!',
      body: 'Congratulations! You\'ve achieved: $achievement',
      data: {
        'type': 'community_milestone',
        'milestone': milestone,
        'achievement': achievement,
      },
    );
  }

  // Send notification for weekly summary
  Future<void> sendWeeklySummaryNotification({
    required String userId,
    required Map<String, dynamic> summary,
    required bool isDonor,
  }) async {
    String title = '📊 Your Weekly Summary';
    String body = '';

    if (isDonor) {
      final mealsProvided = summary['mealsProvided'] ?? 0;
      final peopleHelped = summary['peopleHelped'] ?? 0;
      body =
          'This week you provided $mealsProvided meals and helped $peopleHelped people!';
    } else {
      final mealsReceived = summary['mealsReceived'] ?? 0;
      final moneySaved = summary['moneySaved'] ?? 0.0;
      body =
          'This week you received $mealsReceived meals and saved \$${moneySaved.toStringAsFixed(0)}!';
    }

    await sendNotificationToUser(
      userId: userId,
      title: title,
      body: body,
      data: {
        'type': 'weekly_summary',
        'summary': summary.toString(),
        'isDonor': isDonor.toString(),
      },
    );
  }

  // Send notification for app update
  Future<void> sendAppUpdateNotification({
    required String title,
    required String body,
    String? updateUrl,
  }) async {
    // This would typically be sent to all users
    await _showLocalNotification(
      title: title,
      body: body,
      payload: updateUrl != null
          ? '{"type": "app_update", "updateUrl": "$updateUrl"}'
          : null,
    );
  }

  // Send notification for maintenance
  Future<void> sendMaintenanceNotification({
    required String title,
    required String body,
    DateTime? scheduledTime,
  }) async {
    await _showLocalNotification(
      title: title,
      body: body,
      payload: scheduledTime != null
          ? '{"type": "maintenance", "scheduledTime": "${scheduledTime.toIso8601String()}"}'
          : null,
    );
  }
}

// Background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if needed
  // await Firebase.initializeApp();

  // Handle different types of background messages
  final data = message.data;
  final type = data['type'];

  switch (type) {
    case 'donation_request':
      // Handle donation request in background
      break;
    case 'match_status':
      // Handle match status update in background
      break;
    case 'chat_message':
      // Handle chat message in background
      break;
    case 'donation_expiry':
      // Handle donation expiry in background
      break;
    case 'new_donation_nearby':
      // Handle new nearby donation in background
      break;
    default:
      break;
  }

  // You can also update local storage or perform other background tasks here
  // For example, update unread message count, refresh data, etc.
}
