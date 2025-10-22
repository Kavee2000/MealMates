import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackModel {
  final String id;
  final String matchId;
  final String donorId;
  final String donorName;
  final String recipientId;
  final String recipientName;
  final String donationId;
  final String foodName;
  final double rating;
  final String? review;
  final String? reviewTitle;
  final List<String> tags; // e.g., ['fresh', 'delicious', 'on-time']
  final String
  feedbackType; // 'donor_to_recipient', 'recipient_to_donor', 'app_feedback'
  final String ratedUserId; // ID of the user being rated
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isAnonymous;
  final Map<String, dynamic>? additionalData;

  FeedbackModel({
    required this.id,
    required this.matchId,
    required this.donorId,
    required this.donorName,
    required this.recipientId,
    required this.recipientName,
    required this.donationId,
    required this.foodName,
    required this.rating,
    this.review,
    this.reviewTitle,
    this.tags = const [],
    required this.feedbackType,
    required this.ratedUserId,
    required this.createdAt,
    required this.updatedAt,
    this.isAnonymous = false,
    this.additionalData,
  });

  factory FeedbackModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return FeedbackModel(
      id: doc.id,
      matchId: data['matchId'] ?? '',
      donorId: data['donorId'] ?? '',
      donorName: data['donorName'] ?? '',
      recipientId: data['recipientId'] ?? '',
      recipientName: data['recipientName'] ?? '',
      donationId: data['donationId'] ?? '',
      foodName: data['foodName'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      review: data['review'],
      reviewTitle: data['reviewTitle'],
      tags: List<String>.from(data['tags'] ?? []),
      feedbackType: data['feedbackType'] ?? 'recipient_to_donor',
      ratedUserId: data['ratedUserId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isAnonymous: data['isAnonymous'] ?? false,
      additionalData: data['additionalData'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'matchId': matchId,
      'donorId': donorId,
      'donorName': donorName,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'donationId': donationId,
      'foodName': foodName,
      'rating': rating,
      'review': review,
      'reviewTitle': reviewTitle,
      'tags': tags,
      'feedbackType': feedbackType,
      'ratedUserId': ratedUserId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isAnonymous': isAnonymous,
      'additionalData': additionalData,
    };
  }

  FeedbackModel copyWith({
    String? id,
    String? matchId,
    String? donorId,
    String? donorName,
    String? recipientId,
    String? recipientName,
    String? donationId,
    String? foodName,
    double? rating,
    String? review,
    String? reviewTitle,
    List<String>? tags,
    String? feedbackType,
    String? ratedUserId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isAnonymous,
    Map<String, dynamic>? additionalData,
  }) {
    return FeedbackModel(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      donationId: donationId ?? this.donationId,
      foodName: foodName ?? this.foodName,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      reviewTitle: reviewTitle ?? this.reviewTitle,
      tags: tags ?? this.tags,
      feedbackType: feedbackType ?? this.feedbackType,
      ratedUserId: ratedUserId ?? this.ratedUserId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      additionalData: additionalData ?? this.additionalData,
    );
  }

  // Get rating description
  String get ratingDescription {
    if (rating >= 4.5) return 'Excellent';
    if (rating >= 4.0) return 'Very Good';
    if (rating >= 3.5) return 'Good';
    if (rating >= 3.0) return 'Fair';
    if (rating >= 2.0) return 'Poor';
    return 'Very Poor';
  }

  // Get rating color
  int get ratingColor {
    if (rating >= 4.0) return 0xFF4CAF50; // Green
    if (rating >= 3.0) return 0xFFFF9800; // Orange
    return 0xFFF44336; // Red
  }

  // Check if feedback is for donor
  bool get isForDonor => feedbackType == 'recipient_to_donor';

  // Check if feedback is for recipient
  bool get isForRecipient => feedbackType == 'donor_to_recipient';

  // Check if feedback is for app
  bool get isForApp => feedbackType == 'app_feedback';

  // Get display name based on anonymity
  String get displayName {
    if (isAnonymous) {
      return isForDonor ? 'Anonymous User' : 'Anonymous User';
    }
    return isForDonor ? recipientName : donorName;
  }
}
