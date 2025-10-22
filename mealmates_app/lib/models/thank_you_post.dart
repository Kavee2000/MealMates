import 'package:cloud_firestore/cloud_firestore.dart';

class ThankYouPost {
  final String id;
  final String recipientId;
  final String recipientName;
  final String recipientProfileImage;
  final String donorId;
  final String donorName;
  final String donationId;
  final String title;
  final String message;
  final List<String> imageUrls;
  final DateTime createdAt;
  final bool isSharedOnDonorProfile;
  final String? sharingRequestId;
  final ThankYouPostStatus status;

  ThankYouPost({
    required this.id,
    required this.recipientId,
    required this.recipientName,
    required this.recipientProfileImage,
    required this.donorId,
    required this.donorName,
    required this.donationId,
    required this.title,
    required this.message,
    required this.imageUrls,
    required this.createdAt,
    this.isSharedOnDonorProfile = false,
    this.sharingRequestId,
    this.status = ThankYouPostStatus.pending,
  });

  factory ThankYouPost.fromMap(Map<String, dynamic> map) {
    return ThankYouPost(
      id: map['id'] ?? '',
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      recipientProfileImage: map['recipientProfileImage'] ?? '',
      donorId: map['donorId'] ?? '',
      donorName: map['donorName'] ?? '',
      donationId: map['donationId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isSharedOnDonorProfile: map['isSharedOnDonorProfile'] ?? false,
      sharingRequestId: map['sharingRequestId'],
      status: ThankYouPostStatus.fromString(map['status'] ?? 'pending'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'recipientProfileImage': recipientProfileImage,
      'donorId': donorId,
      'donorName': donorName,
      'donationId': donationId,
      'title': title,
      'message': message,
      'imageUrls': imageUrls,
      'createdAt': Timestamp.fromDate(createdAt),
      'isSharedOnDonorProfile': isSharedOnDonorProfile,
      'sharingRequestId': sharingRequestId,
      'status': status.toString(),
    };
  }

  ThankYouPost copyWith({
    String? id,
    String? recipientId,
    String? recipientName,
    String? recipientProfileImage,
    String? donorId,
    String? donorName,
    String? donationId,
    String? title,
    String? message,
    List<String>? imageUrls,
    DateTime? createdAt,
    bool? isSharedOnDonorProfile,
    String? sharingRequestId,
    ThankYouPostStatus? status,
  }) {
    return ThankYouPost(
      id: id ?? this.id,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      recipientProfileImage:
          recipientProfileImage ?? this.recipientProfileImage,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      donationId: donationId ?? this.donationId,
      title: title ?? this.title,
      message: message ?? this.message,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
      isSharedOnDonorProfile:
          isSharedOnDonorProfile ?? this.isSharedOnDonorProfile,
      sharingRequestId: sharingRequestId ?? this.sharingRequestId,
      status: status ?? this.status,
    );
  }
}

enum ThankYouPostStatus {
  pending,
  approved,
  rejected,
  shared;

  static ThankYouPostStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return ThankYouPostStatus.pending;
      case 'approved':
        return ThankYouPostStatus.approved;
      case 'rejected':
        return ThankYouPostStatus.rejected;
      case 'shared':
        return ThankYouPostStatus.shared;
      default:
        return ThankYouPostStatus.pending;
    }
  }

  @override
  String toString() {
    switch (this) {
      case ThankYouPostStatus.pending:
        return 'pending';
      case ThankYouPostStatus.approved:
        return 'approved';
      case ThankYouPostStatus.rejected:
        return 'rejected';
      case ThankYouPostStatus.shared:
        return 'shared';
    }
  }
}

class PostSharingRequest {
  final String id;
  final String postId;
  final String recipientId;
  final String donorId;
  final String message;
  final DateTime requestedAt;
  final PostSharingRequestStatus status;
  final DateTime? respondedAt;

  PostSharingRequest({
    required this.id,
    required this.postId,
    required this.recipientId,
    required this.donorId,
    required this.message,
    required this.requestedAt,
    this.status = PostSharingRequestStatus.pending,
    this.respondedAt,
  });

  factory PostSharingRequest.fromMap(Map<String, dynamic> map) {
    return PostSharingRequest(
      id: map['id'] ?? '',
      postId: map['postId'] ?? '',
      recipientId: map['recipientId'] ?? '',
      donorId: map['donorId'] ?? '',
      message: map['message'] ?? '',
      requestedAt:
          (map['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: PostSharingRequestStatus.fromString(map['status'] ?? 'pending'),
      respondedAt: (map['respondedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'postId': postId,
      'recipientId': recipientId,
      'donorId': donorId,
      'message': message,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'status': status.toString(),
      'respondedAt': respondedAt != null
          ? Timestamp.fromDate(respondedAt!)
          : null,
    };
  }
}

enum PostSharingRequestStatus {
  pending,
  approved,
  rejected;

  static PostSharingRequestStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return PostSharingRequestStatus.pending;
      case 'approved':
        return PostSharingRequestStatus.approved;
      case 'rejected':
        return PostSharingRequestStatus.rejected;
      default:
        return PostSharingRequestStatus.pending;
    }
  }

  @override
  String toString() {
    switch (this) {
      case PostSharingRequestStatus.pending:
        return 'pending';
      case PostSharingRequestStatus.approved:
        return 'approved';
      case PostSharingRequestStatus.rejected:
        return 'rejected';
    }
  }
}
