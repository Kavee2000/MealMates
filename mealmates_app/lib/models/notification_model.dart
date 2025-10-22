import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationModel {
  final String id;
  final String userId;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    this.isRead = false,
    required this.createdAt,
    this.readAt,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      type: data['type'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      data: Map<String, dynamic>.from(data['data'] ?? {}),
      isRead: data['isRead'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      readAt: (data['readAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'type': type,
      'title': title,
      'body': body,
      'data': data,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
      'readAt': readAt != null ? Timestamp.fromDate(readAt!) : null,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? type,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  // Helper getters for notification types
  bool get isDonationRequest => type == 'donation_request';
  bool get isMatchStatus => type == 'match_status';
  bool get isChatMessage => type == 'chat_message';
  bool get isDonationExpiry => type == 'donation_expiry';
  bool get isNewDonationNearby => type == 'new_donation_nearby';
  bool get isFeedbackRequest => type == 'feedback_request';
  bool get isAdvertisementCreated => type == 'advertisement_created';
  bool get isDeliveryUpdate => type == 'delivery_update';
  bool get isPostSharingRequest => type == 'post_sharing_request';

  // Icon and color based on notification type
  IconData get icon {
    switch (type) {
      case 'donation_request':
        return Icons.restaurant;
      case 'match_status':
        return Icons.handshake;
      case 'chat_message':
        return Icons.chat;
      case 'donation_expiry':
        return Icons.warning;
      case 'new_donation_nearby':
        return Icons.location_on;
      case 'feedback_request':
        return Icons.star;
      case 'advertisement_created':
        return Icons.campaign;
      case 'delivery_update':
        return Icons.local_shipping;
      case 'post_sharing_request':
        return Icons.share;
      default:
        return Icons.notifications;
    }
  }

  Color get color {
    switch (type) {
      case 'donation_request':
        return Colors.orange;
      case 'match_status':
        return Colors.green;
      case 'chat_message':
        return Colors.blue;
      case 'donation_expiry':
        return Colors.red;
      case 'new_donation_nearby':
        return Colors.purple;
      case 'feedback_request':
        return Colors.amber;
      case 'advertisement_created':
        return Colors.indigo;
      case 'delivery_update':
        return Colors.teal;
      case 'post_sharing_request':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  // Formatted time
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
