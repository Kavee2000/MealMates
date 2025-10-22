import 'package:cloud_firestore/cloud_firestore.dart';

class AdvertisementModel {
  final String id;
  final String donorId;
  final String donorName;
  final String title;
  final String description;
  final String? imageUrl;
  final double price;
  final String currency;
  final String category;
  final String location;
  final DateTime expiryDate;
  final String status; // 'active', 'expired', 'sold'
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? paymentDetails;
  final List<String>? tags;
  final int views;
  final int clicks;
  
  // Business advertisement fields
  final String? businessType; // 'hotel', 'restaurant', 'supermarket', 'other'
  final String? businessName;
  final String? businessAddress;
  final String? businessPhone;
  final String? businessEmail;
  final String? offerType; // 'discount', 'free_delivery', 'buy_one_get_one', 'time_limited'
  final double? originalPrice;
  final double? discountPercentage;
  final String? offerDescription;
  final DateTime? offerStartTime;
  final DateTime? offerEndTime;
  final List<String>? businessHours;
  final String? paymentMethod; // 'visa', 'mastercard', 'american_express', 'cash', 'bank_transfer'
  final bool isPaid;
  final String? paymentStatus; // 'pending', 'completed', 'failed'
  final bool isPremium; // Premium advertisement feature

  AdvertisementModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.price,
    this.currency = 'LKR',
    required this.category,
    required this.location,
    required this.expiryDate,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
    this.paymentDetails,
    this.tags,
    this.views = 0,
    this.clicks = 0,
    this.businessType,
    this.businessName,
    this.businessAddress,
    this.businessPhone,
    this.businessEmail,
    this.offerType,
    this.originalPrice,
    this.discountPercentage,
    this.offerDescription,
    this.offerStartTime,
    this.offerEndTime,
    this.businessHours,
    this.paymentMethod,
    this.isPaid = false,
    this.paymentStatus,
    this.isPremium = false,
  });

  factory AdvertisementModel.fromMap(Map<String, dynamic> map) {
    return AdvertisementModel(
      id: map['id'] ?? '',
      donorId: map['donorId'] ?? '',
      donorName: map['donorName'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      price: (map['price'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? 'LKR',
      category: map['category'] ?? '',
      location: map['location'] ?? '',
      expiryDate: map['expiryDate']?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'active',
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
      updatedAt: map['updatedAt']?.toDate() ?? DateTime.now(),
      paymentDetails: map['paymentDetails'],
      tags: List<String>.from(map['tags'] ?? []),
      views: map['views'] ?? 0,
      clicks: map['clicks'] ?? 0,
      businessType: map['businessType'],
      businessName: map['businessName'],
      businessAddress: map['businessAddress'],
      businessPhone: map['businessPhone'],
      businessEmail: map['businessEmail'],
      offerType: map['offerType'],
      originalPrice: map['originalPrice']?.toDouble(),
      discountPercentage: map['discountPercentage']?.toDouble(),
      offerDescription: map['offerDescription'],
      offerStartTime: map['offerStartTime']?.toDate(),
      offerEndTime: map['offerEndTime']?.toDate(),
      businessHours: List<String>.from(map['businessHours'] ?? []),
      paymentMethod: map['paymentMethod'],
      isPaid: map['isPaid'] ?? false,
      paymentStatus: map['paymentStatus'],
      isPremium: map['isPremium'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'donorId': donorId,
      'donorName': donorName,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'currency': currency,
      'category': category,
      'location': location,
      'expiryDate': expiryDate,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'paymentDetails': paymentDetails,
      'tags': tags,
      'views': views,
      'clicks': clicks,
      'businessType': businessType,
      'businessName': businessName,
      'businessAddress': businessAddress,
      'businessPhone': businessPhone,
      'businessEmail': businessEmail,
      'offerType': offerType,
      'originalPrice': originalPrice,
      'discountPercentage': discountPercentage,
      'offerDescription': offerDescription,
      'offerStartTime': offerStartTime,
      'offerEndTime': offerEndTime,
      'businessHours': businessHours,
      'paymentMethod': paymentMethod,
      'isPaid': isPaid,
      'paymentStatus': paymentStatus,
      'isPremium': isPremium,
    };
  }

  AdvertisementModel copyWith({
    String? id,
    String? donorId,
    String? donorName,
    String? title,
    String? description,
    String? imageUrl,
    double? price,
    String? currency,
    String? category,
    String? location,
    DateTime? expiryDate,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? paymentDetails,
    List<String>? tags,
    int? views,
    int? clicks,
    String? businessType,
    String? businessName,
    String? businessAddress,
    String? businessPhone,
    String? businessEmail,
    String? offerType,
    double? originalPrice,
    double? discountPercentage,
    String? offerDescription,
    DateTime? offerStartTime,
    DateTime? offerEndTime,
    List<String>? businessHours,
    String? paymentMethod,
    bool? isPaid,
    String? paymentStatus,
    bool? isPremium,
  }) {
    return AdvertisementModel(
      id: id ?? this.id,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      location: location ?? this.location,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      paymentDetails: paymentDetails ?? this.paymentDetails,
      tags: tags ?? this.tags,
      views: views ?? this.views,
      clicks: clicks ?? this.clicks,
      businessType: businessType ?? this.businessType,
      businessName: businessName ?? this.businessName,
      businessAddress: businessAddress ?? this.businessAddress,
      businessPhone: businessPhone ?? this.businessPhone,
      businessEmail: businessEmail ?? this.businessEmail,
      offerType: offerType ?? this.offerType,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      offerDescription: offerDescription ?? this.offerDescription,
      offerStartTime: offerStartTime ?? this.offerStartTime,
      offerEndTime: offerEndTime ?? this.offerEndTime,
      businessHours: businessHours ?? this.businessHours,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPaid: isPaid ?? this.isPaid,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      isPremium: isPremium ?? this.isPremium,
    );
  }

  // Helper methods
  bool get isBusinessAd => businessType != null;
  bool get isOfferActive {
    if (offerStartTime == null || offerEndTime == null) return true;
    final now = DateTime.now();
    return now.isAfter(offerStartTime!) && now.isBefore(offerEndTime!);
  }
  
  double get discountedPrice {
    if (originalPrice != null && discountPercentage != null) {
      return originalPrice! - (originalPrice! * discountPercentage! / 100);
    }
    return price;
  }

  // Firebase Firestore method
  factory AdvertisementModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AdvertisementModel(
      id: doc.id,
      donorId: data['donorId'] ?? '',
      donorName: data['donorName'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      currency: data['currency'] ?? 'LKR',
      category: data['category'] ?? '',
      location: data['location'] ?? '',
      expiryDate: (data['expiryDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'active',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      paymentDetails: data['paymentDetails'],
      tags: List<String>.from(data['tags'] ?? []),
      views: data['views'] ?? 0,
      clicks: data['clicks'] ?? 0,
      businessType: data['businessType'],
      businessName: data['businessName'],
      businessAddress: data['businessAddress'],
      businessPhone: data['businessPhone'],
      businessEmail: data['businessEmail'],
      offerType: data['offerType'],
      originalPrice: (data['originalPrice'] as num?)?.toDouble(),
      discountPercentage: (data['discountPercentage'] as num?)?.toDouble(),
      offerDescription: data['offerDescription'],
      offerStartTime: (data['offerStartTime'] as Timestamp?)?.toDate(),
      offerEndTime: (data['offerEndTime'] as Timestamp?)?.toDate(),
      businessHours: List<String>.from(data['businessHours'] ?? []),
      paymentMethod: data['paymentMethod'],
      isPaid: data['isPaid'] ?? false,
      paymentStatus: data['paymentStatus'],
      isPremium: data['isPremium'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'donorId': donorId,
      'donorName': donorName,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'currency': currency,
      'category': category,
      'location': location,
      'expiryDate': Timestamp.fromDate(expiryDate),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'paymentDetails': paymentDetails,
      'tags': tags,
      'views': views,
      'clicks': clicks,
      'businessType': businessType,
      'businessName': businessName,
      'businessAddress': businessAddress,
      'businessPhone': businessPhone,
      'businessEmail': businessEmail,
      'offerType': offerType,
      'originalPrice': originalPrice,
      'discountPercentage': discountPercentage,
      'offerDescription': offerDescription,
      'offerStartTime': offerStartTime != null ? Timestamp.fromDate(offerStartTime!) : null,
      'offerEndTime': offerEndTime != null ? Timestamp.fromDate(offerEndTime!) : null,
      'businessHours': businessHours,
      'paymentMethod': paymentMethod,
      'isPaid': isPaid,
      'paymentStatus': paymentStatus,
      'isPremium': isPremium,
    };
  }
}
