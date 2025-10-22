import 'package:cloud_firestore/cloud_firestore.dart';

class MatchModel {
  final String id;
  final String donationId;
  final String donorId;
  final String donorName;
  final String recipientId;
  final String recipientName;
  final String foodName;
  final int requestedQuantity;
  final String status; // pending, accepted, declined, completed, cancelled
  final DateTime requestedAt;
  final DateTime? respondedAt;
  final DateTime? completedAt;
  final String? pickupTime;
  final String? pickupLocation;
  final String? notes;
  final double? rating;
  final String? review;
  final String? deliveryMethod; // 'pickup', 'donor_delivery', 'uber', 'pickme'
  final String? deliveryProvider; // 'uber', 'pickme', 'manual'
  final String?
  deliveryStatus; // 'pending', 'arranged', 'in_progress', 'completed'
  final DateTime? deliveryArrangedAt;
  final String? deliveryNotes;

  MatchModel({
    required this.id,
    required this.donationId,
    required this.donorId,
    required this.donorName,
    required this.recipientId,
    required this.recipientName,
    required this.foodName,
    required this.requestedQuantity,
    required this.status,
    required this.requestedAt,
    this.respondedAt,
    this.completedAt,
    this.pickupTime,
    this.pickupLocation,
    this.notes,
    this.rating,
    this.review,
    this.deliveryMethod,
    this.deliveryProvider,
    this.deliveryStatus,
    this.deliveryArrangedAt,
    this.deliveryNotes,
  });

  factory MatchModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MatchModel(
      id: doc.id,
      donationId: data['donationId'] ?? '',
      donorId: data['donorId'] ?? '',
      donorName: data['donorName'] ?? '',
      recipientId: data['recipientId'] ?? '',
      recipientName: data['recipientName'] ?? '',
      foodName: data['foodName'] ?? '',
      requestedQuantity: data['requestedQuantity'] ?? 0,
      status: data['status'] ?? 'pending',
      requestedAt:
          (data['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      respondedAt: (data['respondedAt'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      pickupTime: data['pickupTime'],
      pickupLocation: data['pickupLocation'],
      notes: data['notes'],
      rating: (data['rating'] as num?)?.toDouble(),
      review: data['review'],
      deliveryMethod: data['deliveryMethod'],
      deliveryProvider: data['deliveryProvider'],
      deliveryStatus: data['deliveryStatus'],
      deliveryArrangedAt: (data['deliveryArrangedAt'] as Timestamp?)?.toDate(),
      deliveryNotes: data['deliveryNotes'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'donationId': donationId,
      'donorId': donorId,
      'donorName': donorName,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'foodName': foodName,
      'requestedQuantity': requestedQuantity,
      'status': status,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'respondedAt': respondedAt != null
          ? Timestamp.fromDate(respondedAt!)
          : null,
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
      'pickupTime': pickupTime,
      'pickupLocation': pickupLocation,
      'notes': notes,
      'rating': rating,
      'review': review,
      'deliveryMethod': deliveryMethod,
      'deliveryProvider': deliveryProvider,
      'deliveryStatus': deliveryStatus,
      'deliveryArrangedAt': deliveryArrangedAt != null
          ? Timestamp.fromDate(deliveryArrangedAt!)
          : null,
      'deliveryNotes': deliveryNotes,
    };
  }

  MatchModel copyWith({
    String? id,
    String? donationId,
    String? donorId,
    String? donorName,
    String? recipientId,
    String? recipientName,
    String? foodName,
    int? requestedQuantity,
    String? status,
    DateTime? requestedAt,
    DateTime? respondedAt,
    DateTime? completedAt,
    String? pickupTime,
    String? pickupLocation,
    String? notes,
    double? rating,
    String? review,
    String? deliveryMethod,
    String? deliveryProvider,
    String? deliveryStatus,
    DateTime? deliveryArrangedAt,
    String? deliveryNotes,
  }) {
    return MatchModel(
      id: id ?? this.id,
      donationId: donationId ?? this.donationId,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      foodName: foodName ?? this.foodName,
      requestedQuantity: requestedQuantity ?? this.requestedQuantity,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      respondedAt: respondedAt ?? this.respondedAt,
      completedAt: completedAt ?? this.completedAt,
      pickupTime: pickupTime ?? this.pickupTime,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      deliveryProvider: deliveryProvider ?? this.deliveryProvider,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      deliveryArrangedAt: deliveryArrangedAt ?? this.deliveryArrangedAt,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
    );
  }
}
