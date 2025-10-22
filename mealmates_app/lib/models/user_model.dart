// =============================================================================
// USER MODEL - USER PROFILE DATA STRUCTURE
// =============================================================================
// This model represents a user profile in the MealMates application.
// It contains all user information including personal details, preferences,
// location data, and account status.
//
// KEY FEATURES:
// - Personal information (name, email, phone)
// - Role management (donor/recipient)
// - Location data for proximity matching
// - User preferences and dietary restrictions
// - Rating and verification system
// - Organization support for businesses
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Default role: Line 9 (change 'donor' to 'recipient' or vice versa)
// - Default rating: Line 19 (change 0.0 to different starting rating)
// - Default verification: Line 21 (change false to true for auto-verification)
// - Default active status: Line 22 (change true to false for inactive by default)
// - Add new fields: Add new properties to the model
// - Change field types: Modify data types
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String name;
  final String? phoneNumber;
  final String? profileImageUrl;
  final String
  role; // VIVA TIP: CHANGE THIS - User role (can change 'donor' to 'giver', 'recipient' to 'receiver', etc.)
  final String? organizationId;
  final String? organizationName;
  final String? bio;
  final String? address;
  final String? district;
  final double? latitude;
  final double? longitude;
  final List<String> preferences;
  final List<String> dietaryRestrictions;
  final double rating;
  final int totalRatings;
  final bool isVerified;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastActiveAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.phoneNumber,
    this.profileImageUrl,
    required this.role,
    this.organizationId,
    this.organizationName,
    this.bio,
    this.address,
    this.district,
    this.latitude,
    this.longitude,
    this.preferences = const [],
    this.dietaryRestrictions = const [],
    this.rating =
        0.0, // VIVA TIP: CHANGE THIS - Default rating (can change to 5.0, 3.0, etc.)
    this.totalRatings =
        0, // VIVA TIP: CHANGE THIS - Default total ratings (can change to 1, 5, etc.)
    this.isVerified =
        false, // VIVA TIP: CHANGE THIS - Default verification (can change to true for auto-verification)
    this.isActive =
        true, // VIVA TIP: CHANGE THIS - Default active status (can change to false for inactive by default)
    required this.createdAt,
    required this.updatedAt,
    this.lastActiveAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      phoneNumber: data['phoneNumber'],
      profileImageUrl: data['profileImageUrl'],
      role: data['role'] ?? 'recipient',
      organizationId: data['organizationId'],
      organizationName: data['organizationName'],
      bio: data['bio'],
      address: data['address'],
      district: data['district'],
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      preferences: List<String>.from(data['preferences'] ?? []),
      dietaryRestrictions: List<String>.from(data['dietaryRestrictions'] ?? []),
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: data['totalRatings'] ?? 0,
      isVerified: data['isVerified'] ?? false,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastActiveAt: (data['lastActiveAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'role': role,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'bio': bio,
      'address': address,
      'district': district,
      'latitude': latitude,
      'longitude': longitude,
      'preferences': preferences,
      'dietaryRestrictions': dietaryRestrictions,
      'rating': rating,
      'totalRatings': totalRatings,
      'isVerified': isVerified,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'lastActiveAt': lastActiveAt != null
          ? Timestamp.fromDate(lastActiveAt!)
          : null,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? phoneNumber,
    String? profileImageUrl,
    String? role,
    String? organizationId,
    String? organizationName,
    String? bio,
    String? address,
    String? district,
    double? latitude,
    double? longitude,
    List<String>? preferences,
    List<String>? dietaryRestrictions,
    double? rating,
    int? totalRatings,
    bool? isVerified,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastActiveAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role ?? this.role,
      organizationId: organizationId ?? this.organizationId,
      organizationName: organizationName ?? this.organizationName,
      bio: bio ?? this.bio,
      address: address ?? this.address,
      district: district ?? this.district,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      preferences: preferences ?? this.preferences,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}
