// =============================================================================
// DONATION MODEL - FOOD DONATION DATA STRUCTURE
// =============================================================================
// This model represents a food donation in the MealMates application.
// It defines the complete structure for food donations including donor information,
// food details, location, timing, and status tracking.
//
// KEY FEATURES:
// - Complete donor identification and contact information
// - Detailed food description and quantity specifications
// - Location-based pickup coordination
// - Time-sensitive expiry management
// - Status tracking for donation lifecycle
// - Dietary information for recipient preferences
// - Verification and quality assurance flags
//
// DATA FLOW:
// 1. Donor creates donation with required fields
// 2. Model validates and structures data for storage
// 3. Data is persisted to Firestore database
// 4. Recipients browse and filter available donations
// 5. Status updates as donations are claimed/expired
//
// FIREBASE INTEGRATION:
// - fromFirestore(): Converts Firestore documents to model instances
// - toFirestore(): Converts model instances to Firestore documents
// - Handles timestamp conversions and data validation
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Default status: Line 91 (change 'available' to 'pending', 'active', etc.)
// - Default quantity type: Line 58 (change 'portions' to 'servings', 'items', etc.)
// - Default dietary info: Line 106 (change empty list to default values)
// - Default verification: Line 109 (change false to true for auto-verification)
// - Add new fields: Add new properties to the model
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';

class DonationModel {
  // ===== IDENTIFICATION FIELDS =====
  // Core identifiers for the donation and donor

  /// Unique identifier for the donation (Firestore document ID)
  final String id;

  /// Unique identifier of the donor (Firebase Auth UID)
  final String donorId;

  /// Display name of the donor for recipient identification
  final String donorName;

  // ===== FOOD DETAIL FIELDS =====
  // Information about the food being donated

  /// Name or title of the food item being donated
  final String foodName;

  /// Detailed description of the food item
  final String description;

  /// Quantity of food available for donation
  final int quantity;

  /// Unit of measurement for the quantity (portions, items, kg, etc.)
  final String
  quantityType; // VIVA TIP: CHANGE THIS - Default quantity type (can change to 'servings', 'items', etc.)

  /// Optional image URL showing the food item
  final String? imageUrl;

  /// Optional title for the donation (alternative to foodName)
  final String? title;

  /// Food category for better organization and filtering
  final String? category;

  // ===== LOCATION AND PICKUP FIELDS =====
  // Information for coordinating food pickup

  /// Human-readable pickup location description
  final String pickupLocation;

  /// District where the pickup location is located
  final String? district;

  /// Latitude coordinate for map-based location services
  final double? latitude;

  /// Longitude coordinate for map-based location services
  final double? longitude;

  // ===== TIMING AND STATUS FIELDS =====
  // Information about when the donation is available and its current state

  /// Date and time when the food expires and is no longer safe
  final DateTime expiryDate;

  /// Current status of the donation (available, reserved, claimed, expired)
  final String
  status; // VIVA TIP: CHANGE THIS - Default status (can change to 'pending', 'active', etc.)

  /// Date and time when the donation was created
  final DateTime createdAt;

  /// Date and time when the donation was last updated
  final DateTime updatedAt;

  // ===== ADDITIONAL INFORMATION FIELDS =====
  // Supplementary details for better recipient matching

  /// Additional notes or special instructions from the donor
  final String? additionalNotes;

  /// List of dietary information tags (vegetarian, vegan, gluten-free, etc.)
  final List<String> dietaryInfo;

  /// Flag indicating if the donation has been verified for quality/safety
  final bool isVerified;

  // ===== CONSTRUCTOR =====
  // Creates a new donation model instance with required and optional fields

  DonationModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.foodName,
    required this.description,
    required this.quantity,
    required this.quantityType,
    this.imageUrl,
    required this.pickupLocation,
    this.district,
    this.additionalNotes,
    required this.expiryDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.latitude,
    this.longitude,
    this.dietaryInfo = const [],
    this.isVerified = false,
    this.category,
    this.title,
  });

  // ===== FIREBASE INTEGRATION METHODS =====
  // Methods for converting between Firestore documents and model instances

  /// Create a DonationModel instance from a Firestore document
  /// This method handles data type conversions and provides default values
  /// for missing or null fields to ensure data integrity
  ///
  /// Parameters:
  /// - doc: Firestore DocumentSnapshot containing donation data
  ///
  /// Returns:
  /// - DonationModel instance with data from the document
  factory DonationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DonationModel(
      id: doc.id, // Use document ID as model ID
      donorId: data['donorId'] ?? '', // Default to empty string if missing
      donorName: data['donorName'] ?? '', // Default to empty string if missing
      foodName: data['foodName'] ?? '', // Default to empty string if missing
      description:
          data['description'] ?? '', // Default to empty string if missing
      quantity: data['quantity'] ?? 0, // Default to 0 if missing
      quantityType:
          data['quantityType'] ??
          'portions', // Default to 'portions' if missing
      imageUrl: data['imageUrl'], // Allow null for optional field
      pickupLocation:
          data['pickupLocation'] ?? '', // Default to empty string if missing
      district: data['district'], // Allow null for optional field
      additionalNotes: data['additionalNotes'], // Allow null for optional field
      expiryDate:
          (data['expiryDate'] as Timestamp?)?.toDate() ??
          DateTime.now(), // Convert timestamp or use current time
      status:
          data['status'] ?? 'available', // Default to 'available' if missing
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(), // Convert timestamp or use current time
      updatedAt:
          (data['updatedAt'] as Timestamp?)?.toDate() ??
          DateTime.now(), // Convert timestamp or use current time
      latitude: (data['latitude'] as num?)
          ?.toDouble(), // Convert number to double or allow null
      longitude: (data['longitude'] as num?)
          ?.toDouble(), // Convert number to double or allow null
      dietaryInfo: List<String>.from(
        data['dietaryInfo'] ?? [],
      ), // Convert to string list or use empty list
      isVerified: data['isVerified'] ?? false, // Default to false if missing
      category: data['category'], // Allow null for optional field
      title: data['title'], // Allow null for optional field
    );
  }

  /// Convert the DonationModel instance to a Firestore document
  /// This method prepares the model data for storage in Firestore,
  /// converting DateTime objects to Timestamps and handling optional fields
  ///
  /// Returns:
  /// - Map containing all model data ready for Firestore storage
  Map<String, dynamic> toFirestore() {
    return {
      'donorId': donorId,
      'donorName': donorName,
      'foodName': foodName,
      'description': description,
      'quantity': quantity,
      'quantityType': quantityType,
      'imageUrl': imageUrl,
      'pickupLocation': pickupLocation,
      'district': district,
      'additionalNotes': additionalNotes,
      'expiryDate': Timestamp.fromDate(
        expiryDate,
      ), // Convert DateTime to Timestamp
      'status': status,
      'createdAt': Timestamp.fromDate(
        createdAt,
      ), // Convert DateTime to Timestamp
      'updatedAt': Timestamp.fromDate(
        updatedAt,
      ), // Convert DateTime to Timestamp
      'latitude': latitude,
      'longitude': longitude,
      'dietaryInfo': dietaryInfo,
      'isVerified': isVerified,
      'category': category,
      'title': title,
    };
  }

  // ===== UTILITY METHODS =====
  // Helper methods for creating modified copies of the model

  /// Create a copy of the current model with specified fields updated
  /// This method is useful for updating donation information without
  /// creating a completely new instance
  ///
  /// Parameters:
  /// - All fields are optional and will use current values if not specified
  ///
  /// Returns:
  /// - New DonationModel instance with updated fields
  DonationModel copyWith({
    String? id,
    String? donorId,
    String? donorName,
    String? foodName,
    String? description,
    int? quantity,
    String? quantityType,
    String? imageUrl,
    String? pickupLocation,
    String? district,
    String? additionalNotes,
    DateTime? expiryDate,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? latitude,
    double? longitude,
    List<String>? dietaryInfo,
    bool? isVerified,
  }) {
    return DonationModel(
      id: id ?? this.id, // Use new value or keep current
      donorId: donorId ?? this.donorId, // Use new value or keep current
      donorName: donorName ?? this.donorName, // Use new value or keep current
      foodName: foodName ?? this.foodName, // Use new value or keep current
      description:
          description ?? this.description, // Use new value or keep current
      quantity: quantity ?? this.quantity, // Use new value or keep current
      quantityType:
          quantityType ?? this.quantityType, // Use new value or keep current
      imageUrl: imageUrl ?? this.imageUrl, // Use new value or keep current
      pickupLocation:
          pickupLocation ??
          this.pickupLocation, // Use new value or keep current
      district: district ?? this.district, // Use new value or keep current
      additionalNotes:
          additionalNotes ??
          this.additionalNotes, // Use new value or keep current
      expiryDate:
          expiryDate ?? this.expiryDate, // Use new value or keep current
      status: status ?? this.status, // Use new value or keep current
      createdAt: createdAt ?? this.createdAt, // Use new value or keep current
      updatedAt: updatedAt ?? this.updatedAt, // Use new value or keep current
      latitude: latitude ?? this.latitude, // Use new value or keep current
      longitude: longitude ?? this.longitude, // Use new value or keep current
      dietaryInfo:
          dietaryInfo ?? this.dietaryInfo, // Use new value or keep current
      isVerified:
          isVerified ?? this.isVerified, // Use new value or keep current
    );
  }
}
