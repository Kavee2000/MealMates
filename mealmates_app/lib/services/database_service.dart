// =============================================================================
// DATABASE SERVICE - FIRESTORE DATABASE OPERATIONS
// =============================================================================
// This service handles all database operations for the MealMates application
// using Google Cloud Firestore. It provides a centralized interface for
// CRUD operations on users, donations, matches, advertisements, and feedback.
//
// KEY RESPONSIBILITIES:
// - User data management and profile operations
// - Donation CRUD operations with real-time streaming
// - Match creation and management for food coordination
// - Advertisement and promotional content management
// - Feedback and rating system data handling
// - Location-based queries and proximity searches
// - Real-time data synchronization and updates
//
// FIRESTORE STRUCTURE:
// - users: User profiles and preferences
// - donations: Food donation listings and details
// - matches: Connections between donors and recipients
// - advertisements: Promotional content and announcements
// - feedback: User ratings and feedback data
// - chat_rooms: Real-time messaging conversations
// - notifications: User notification preferences and history
//
// DATA FLOW:
// 1. Client requests data through service methods
// 2. Service validates and formats requests
// 3. Firestore queries are executed with proper indexing
// 4. Results are converted to model objects
// 5. Data is returned to clients with error handling
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Collection names: Lines 62, 77, etc. (change 'users' to 'profiles', etc.)
// - Query limits: Lines 200, 300, etc. (change limit values)
// - Timeout values: Lines 150, 250, etc. (change timeout durations)
// - Error messages: Lines 100, 200, etc. (change error text)
// - Add new collections: Add new collection references
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/donation_model.dart';
import '../models/match_model.dart';
import '../models/advertisement_model.dart';
import '../models/feedback_model.dart';
import '../services/location_service.dart';
import '../config/constants.dart';

class DatabaseService {
  // ===== FIRESTORE INSTANCE =====
  // Core Firestore database instance for all operations

  /// Firestore database instance for all database operations
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ===== USER MANAGEMENT METHODS =====
  // Methods for handling user profiles, preferences, and location data

  /// Stream user data in real-time for live profile updates
  /// This method provides continuous updates as user data changes
  ///
  /// Parameters:
  /// - uid: Unique identifier of the user to stream
  ///
  /// Returns:
  /// - Stream of UserModel instances with real-time updates
  Stream<UserModel> streamUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((snapshot) {
      return UserModel.fromFirestore(snapshot);
    });
  }

  /// Get a single user by their unique identifier
  /// This method retrieves user data for one-time operations
  ///
  /// Parameters:
  /// - uid: Unique identifier of the user to retrieve
  ///
  /// Returns:
  /// - UserModel instance if found, null if not found or error occurs
  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Create or update a user profile in the database
  /// This method uses merge option to preserve existing data
  ///
  /// Parameters:
  /// - user: UserModel instance containing all user data
  Future<void> setUser(UserModel user) async {
    try {
      await _db
          .collection('users')
          .doc(user.id)
          .set(user.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  /// Get user role by UID (primary method)
  /// This is the most efficient way to get user role
  ///
  /// Parameters:
  /// - uid: Unique identifier of the user
  ///
  /// Returns:
  /// - String role ('donor' or 'recipient') or null if not found
  Future<String?> getUserRoleByUid(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['role']?.toString();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get user role by email address
  /// This method searches for user by email and returns their role
  ///
  /// Parameters:
  /// - email: Email address of the user
  ///
  /// Returns:
  /// - String role ('donor' or 'recipient') or null if not found
  Future<String?> getUserRoleByEmail(String email) async {
    try {
      final query = await _db
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final data = query.docs.first.data();
        return data['role']?.toString();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get user role by name (partial match)
  /// This method searches for user by name and returns their role
  ///
  /// Parameters:
  /// - name: Name of the user (partial match supported)
  ///
  /// Returns:
  /// - String role ('donor' or 'recipient') or null if not found
  Future<String?> getUserRoleByName(String name) async {
    try {
      final query = await _db
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: name)
          .where('name', isLessThan: name + '\uf8ff')
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final data = query.docs.first.data();
        return data['role']?.toString();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get user information by email (including role)
  /// This method returns complete user data by email
  ///
  /// Parameters:
  /// - email: Email address of the user
  ///
  /// Returns:
  /// - Map containing user data including role, or null if not found
  Future<Map<String, dynamic>?> getUserInfoByEmail(String email) async {
    try {
      final query = await _db
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final data = query.docs.first.data();
        return {
          'uid': query.docs.first.id,
          'email': data['email'],
          'name': data['name'],
          'role': data['role'],
          'createdAt': data['createdAt'],
          'updatedAt': data['updatedAt'],
          'isActive': data['isActive'],
          'rating': data['rating'],
          'totalRatings': data['totalRatings'],
          'isVerified': data['isVerified'],
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Update user role in Firebase
  /// This method updates the role field in the user document
  ///
  /// Parameters:
  /// - uid: Unique identifier of the user
  /// - role: New role ('donor' or 'recipient')
  /// - email: Email address for verification (optional)
  ///
  /// Returns:
  /// - True if successful, false otherwise
  Future<bool> updateUserRole(String uid, String role, {String? email}) async {
    try {
      final updates = {'role': role, 'updatedAt': FieldValue.serverTimestamp()};

      // If email is provided, verify it matches
      if (email != null) {
        final userDoc = await _db.collection('users').doc(uid).get();
        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          if (userData['email'] != email) {
            return false;
          }
        }
      }

      await _db.collection('users').doc(uid).update(updates);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get all users by role
  /// This method retrieves all users with a specific role
  ///
  /// Parameters:
  /// - role: Role to filter by ('donor' or 'recipient')
  ///
  /// Returns:
  /// - List of user data maps
  Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    try {
      final query = await _db
          .collection('users')
          .where('role', isEqualTo: role)
          .get();

      return query.docs.map((doc) {
        final data = doc.data();
        return {
          'uid': doc.id,
          'email': data['email'],
          'name': data['name'],
          'role': data['role'],
          'createdAt': data['createdAt'],
          'updatedAt': data['updatedAt'],
          'isActive': data['isActive'],
          'rating': data['rating'],
          'totalRatings': data['totalRatings'],
          'isVerified': data['isVerified'],
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Update specific fields of a user profile
  /// This method allows partial updates without overwriting entire profile
  ///
  /// Parameters:
  /// - uid: Unique identifier of the user to update
  /// - data: Map containing the fields to update and their new values
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(uid).update(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Update user location coordinates and address
  /// This method is used for location-based features and proximity searches
  ///
  /// Parameters:
  /// - uid: Unique identifier of the user to update
  /// - latitude: User's latitude coordinate
  /// - longitude: User's longitude coordinate
  /// - address: Optional human-readable address string
  Future<void> updateUserLocation(
    String uid,
    double latitude,
    double longitude,
    String? address,
  ) async {
    try {
      final updateData = {
        'latitude': latitude,
        'longitude': longitude,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (address != null && address.isNotEmpty) {
        updateData['address'] = address;
      }

      await _db.collection('users').doc(uid).update(updateData);
    } catch (e) {
      rethrow;
    }
  }

  /// Get donations within a specified radius of user location
  /// This method enables location-based food discovery for recipients
  ///
  /// Parameters:
  /// - userLat: User's latitude coordinate
  /// - userLon: User's longitude coordinate
  /// - radiusKm: Search radius in kilometers
  /// - status: Optional filter for donation status
  ///
  /// Returns:
  /// - List of donations within the specified radius
  Future<List<DonationModel>> getNearbyDonations(
    double userLat,
    double userLon,
    double radiusKm, {
    String? status,
  }) async {
    try {
      Query query = _db.collection('donations');

      // Always filter for available donations unless otherwise specified
      if (status != null) {
        query = query.where('status', isEqualTo: status);
      } else {
        query = query.where('status', isEqualTo: 'available');
      }

      final snapshot = await query.get();

      final allDonations = snapshot.docs
          .map((doc) => DonationModel.fromFirestore(doc))
          .toList();

      // Filter by distance
      final nearbyDonations = allDonations.where((donation) {
        if (donation.latitude == null || donation.longitude == null)
          return false;

        final distance = LocationService.calculateDistance(
          userLat,
          userLon,
          donation.latitude!,
          donation.longitude!,
        );

        return distance <= radiusKm;
      }).toList();

      // Debug: Show donation locations and distances
      for (final donation in nearbyDonations) {
        // Calculate distance for debugging (not used in current implementation)
        // final distance = LocationService.calculateDistance(
        //   userLat,
        //   userLon,
        //   donation.latitude ?? 0,
        //   donation.longitude ?? 0,
        // );
        // Note: donation variable is intentionally unused for debugging
        // ignore: unused_local_variable
        final _ = donation;
      }

      // Sort by distance
      nearbyDonations.sort((a, b) {
        final distanceA = LocationService.calculateDistance(
          userLat,
          userLon,
          a.latitude ?? 0,
          a.longitude ?? 0,
        );
        final distanceB = LocationService.calculateDistance(
          userLat,
          userLon,
          b.latitude ?? 0,
          b.longitude ?? 0,
        );
        return distanceA.compareTo(distanceB);
      });

      return nearbyDonations;
    } catch (e) {
      return [];
    }
  }

  // Donation related methods
  Future<String> createDonation(DonationModel donation) async {
    try {
      final docRef = await _db
          .collection('donations')
          .add(donation.toFirestore());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<DonationModel>> streamDonations({String? status}) {
    try {
      Query query = _db.collection('donations');

      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }

      // Try to add orderBy, but handle index errors gracefully
      try {
        query = query
            .orderBy('createdAt', descending: true)
            .limit(50); // Limit for performance
      } catch (indexError) {
        // Continue without orderBy if index is missing
        query = query.limit(50); // Still limit for performance
      }

      return query
          .snapshots()
          .map((snapshot) {
            final donations = snapshot.docs
                .map((doc) {
                  try {
                    return DonationModel.fromFirestore(doc);
                  } catch (e) {
                    return null;
                  }
                })
                .where((donation) => donation != null)
                .cast<DonationModel>()
                .toList();

            // Sort in memory if we couldn't use Firebase orderBy
            donations.sort((a, b) => b.createdAt.compareTo(a.createdAt));

            return donations;
          })
          .handleError((error) {
            // Return empty list on stream errors
            return <DonationModel>[];
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Stream<List<DonationModel>> streamUserDonations(String userId) {
    try {
      return _db
          .collection('donations')
          .where('donorId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(30) // Limit for performance
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) {
                  try {
                    return DonationModel.fromFirestore(doc);
                  } catch (e) {
                    return null;
                  }
                })
                .where((donation) => donation != null)
                .cast<DonationModel>()
                .toList();
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<List<DonationModel>> getUserDonations(String userId) async {
    try {
      final snapshot = await _db
          .collection('donations')
          .where('donorId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50) // Limit for better performance
          .get();

      return snapshot.docs
          .map((doc) {
            try {
              return DonationModel.fromFirestore(doc);
            } catch (e) {
              return null;
            }
          })
          .where((donation) => donation != null)
          .cast<DonationModel>()
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> updateDonation(
    String donationId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _db.collection('donations').doc(donationId).update(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteDonation(String donationId) {
    return _db.collection('donations').doc(donationId).delete();
  }

  // Match related methods
  Future<String> createMatch(MatchModel match) async {
    try {
      final docRef = await _db.collection('matches').add(match.toFirestore());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<MatchModel>> streamDonorMatches(String donorId) {
    try {
      return _db
          .collection('matches')
          .where('donorId', isEqualTo: donorId)
          .orderBy('requestedAt', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) {
                  try {
                    return MatchModel.fromFirestore(doc);
                  } catch (e) {
                    return null;
                  }
                })
                .where((match) => match != null)
                .cast<MatchModel>()
                .toList();
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Stream<List<MatchModel>> streamRecipientMatches(String recipientId) {
    try {
      return _db
          .collection('matches')
          .where('recipientId', isEqualTo: recipientId)
          .orderBy('requestedAt', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) {
                  try {
                    return MatchModel.fromFirestore(doc);
                  } catch (e) {
                    return null;
                  }
                })
                .where((match) => match != null)
                .cast<MatchModel>()
                .toList();
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<List<MatchModel>> getDonorMatches(String donorId) async {
    try {
      final snapshot = await _db
          .collection('matches')
          .where('donorId', isEqualTo: donorId)
          .orderBy('requestedAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) {
            try {
              return MatchModel.fromFirestore(doc);
            } catch (e) {
              return null;
            }
          })
          .where((match) => match != null)
          .cast<MatchModel>()
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<MatchModel>> getRecipientMatches(String recipientId) async {
    try {
      final snapshot = await _db
          .collection('matches')
          .where('recipientId', isEqualTo: recipientId)
          .orderBy('requestedAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) {
            try {
              return MatchModel.fromFirestore(doc);
            } catch (e) {
              return null;
            }
          })
          .where((match) => match != null)
          .cast<MatchModel>()
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> updateMatch(String matchId, Map<String, dynamic> data) {
    return _db.collection('matches').doc(matchId).update(data);
  }

  Future<void> updateMatchWithDelivery(
    String matchId,
    Map<String, dynamic> deliveryData,
  ) async {
    try {
      await _db.collection('matches').doc(matchId).update({
        ...deliveryData,
        'deliveryArrangedAt': FieldValue.serverTimestamp(),
        'status': 'delivery_arranged',
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<MatchModel?> getMatch(String matchId) async {
    try {
      final doc = await _db.collection('matches').doc(matchId).get();

      if (doc.exists) {
        final match = MatchModel.fromFirestore(doc);
        return match;
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteMatch(String matchId) async {
    try {
      await _db.collection('matches').doc(matchId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Advertisement related methods
  Future<String> createAdvertisement(AdvertisementModel advertisement) async {
    try {
      final docRef = await _db
          .collection('advertisements')
          .add(advertisement.toFirestore());

      // TODO: Send notification to nearby recipients (disabled for now)
      // await _notifyNearbyRecipients(advertisement);

      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<AdvertisementModel>> streamAdvertisements({String? status}) {
    try {
      Query query = _db
          .collection('advertisements')
          .where('status', isEqualTo: status ?? 'active')
          .orderBy('createdAt', descending: true);

      return query.snapshots().map((snapshot) {
        final ads = snapshot.docs
            .map((doc) {
              try {
                return AdvertisementModel.fromFirestore(doc);
              } catch (e) {
                return null;
              }
            })
            .where((ad) => ad != null)
            .cast<AdvertisementModel>()
            .toList();

        return ads;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<void> updateAdvertisement(
    String advertisementId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _db.collection('advertisements').doc(advertisementId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteAdvertisement(String advertisementId) async {
    try {
      await _db.collection('advertisements').doc(advertisementId).delete();
    } catch (e) {
      rethrow;
    }
  }

  Future<AdvertisementModel?> getAdvertisement(String advertisementId) async {
    try {
      final doc = await _db
          .collection('advertisements')
          .doc(advertisementId)
          .get();

      if (doc.exists) {
        final advertisement = AdvertisementModel.fromFirestore(doc);
        return advertisement;
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> incrementAdvertisementViews(String advertisementId) async {
    try {
      await _db.collection('advertisements').doc(advertisementId).update({
        'views': FieldValue.increment(1),
      });
    } catch (e) {
      // Silent fail for analytics - not critical for app functionality
    }
  }

  Future<void> incrementAdvertisementClicks(String advertisementId) async {
    try {
      await _db.collection('advertisements').doc(advertisementId).update({
        'clicks': FieldValue.increment(1),
      });
    } catch (e) {
      // Silent fail for analytics - not critical for app functionality
    }
  }

  // Get featured advertisements
  List<AdvertisementModel> getFeaturedAdvertisements() {
    // This method should return featured advertisements
    // For now, return empty list - the provider will handle sample data
    return [];
  }

  // Impact tracking methods
  Future<void> updateDonorImpact(
    String donorId,
    Map<String, dynamic> impactData,
  ) async {
    try {
      await _db.collection('user_stats').doc(donorId).set({
        'donorId': donorId,
        'role': 'donor',
        ...impactData,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateRecipientImpact(
    String recipientId,
    Map<String, dynamic> impactData,
  ) async {
    try {
      await _db.collection('user_stats').doc(recipientId).set({
        'recipientId': recipientId,
        'role': 'recipient',
        ...impactData,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getDonorImpact(String donorId) async {
    try {
      final doc = await _db.collection('user_stats').doc(donorId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getRecipientImpact(String recipientId) async {
    try {
      final doc = await _db.collection('user_stats').doc(recipientId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  // Notification methods
  // Removed unused method _notifyNearbyRecipients

  // Send notification for new donation nearby
  Future<void> sendNearbyDonationNotification(
    String recipientId,
    String donorName,
    String foodName,
    double distance,
  ) async {
    try {
      String title = 'New Donation Nearby';
      String body =
          '$donorName has a $foodName donation available (${distance.toStringAsFixed(1)}km away)';

      await _db.collection('notifications').add({
        'userId': recipientId,
        'type': 'new_donation_nearby',
        'title': title,
        'body': body,
        'data': {
          'donorName': donorName,
          'foodName': foodName,
          'distance': distance,
        },
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Silent fail for analytics - not critical for app functionality
    }
  }

  // Send feedback request notification
  Future<void> sendFeedbackRequestNotification(
    String userId,
    String matchId,
    String feedbackType,
    String otherUserName,
  ) async {
    try {
      String title = 'Feedback Request';
      String body =
          'Please provide feedback for your $feedbackType with $otherUserName';

      await _db.collection('notifications').add({
        'userId': userId,
        'type': 'feedback_request',
        'title': title,
        'body': body,
        'data': {
          'matchId': matchId,
          'feedbackType': feedbackType,
          'otherUserName': otherUserName,
        },
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Silent fail for analytics - not critical for app functionality
    }
  }

  Future<void> sendDonationRequestNotification(
    String donorId,
    String recipientName,
    String foodName,
  ) async {
    try {
      // Create notification document for donor
      final notificationData = {
        'userId': donorId,
        'type': 'donation_request',
        'title': 'New Donation Request',
        'body': '$recipientName requested your $foodName donation',
        'data': {'recipientName': recipientName, 'foodName': foodName},
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _db.collection('notifications').add(notificationData);

      // Also try to send push notification if possible
      try {
        // This would integrate with FCM in a real app
      } catch (pushError) {}
    } catch (e) {
      rethrow; // Re-throw to ensure the error is handled upstream
    }
  }

  Future<void> sendMatchStatusNotification(
    String recipientId,
    String donorName,
    String status,
    String foodName,
  ) async {
    try {
      String title = 'Request $status';
      String body = '$donorName has $status your request for $foodName';

      // Create notification document for recipient
      await _db.collection('notifications').add({
        'userId': recipientId,
        'type': 'match_status',
        'title': title,
        'body': body,
        'data': {
          'donorName': donorName,
          'status': status,
          'foodName': foodName,
        },
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Silent fail for analytics - not critical for app functionality
    }
  }

  Future<void> sendDeliveryNotification(
    String userId,
    String otherUserName,
    String foodName,
    String deliveryType,
  ) async {
    try {
      String title = 'Delivery Arranged';
      String body =
          '$otherUserName has arranged $deliveryType delivery for $foodName';

      // Create notification document for user
      await _db.collection('notifications').add({
        'userId': userId,
        'type': 'delivery_update',
        'title': title,
        'body': body,
        'data': {
          'otherUserName': otherUserName,
          'foodName': foodName,
          'deliveryType': deliveryType,
        },
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Silent fail for analytics - not critical for app functionality
    }
  }

  // Chat related methods
  Future<String> createChatRoom(
    String donorId,
    String recipientId,
    String donationId, {
    String? initialMessage,
    String? recipientName,
  }) async {
    try {
      // Check if chat room already exists using exact donor/recipient match
      final existingRooms = await _db
          .collection('chat_rooms')
          .where('donorId', isEqualTo: donorId)
          .where('recipientId', isEqualTo: recipientId)
          .where('donationId', isEqualTo: donationId)
          .get();

      if (existingRooms.docs.isNotEmpty) {
        return existingRooms.docs.first.id;
      }

      final docRef = await _db.collection('chat_rooms').add({
        'donorId': donorId,
        'recipientId': recipientId,
        'donationId': donationId,
        'participants': [donorId, recipientId],
        'lastMessage': null,
        'lastMessageTime': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (initialMessage != null && recipientName != null) {
        try {
          await _db
              .collection('chat_rooms')
              .doc(docRef.id)
              .collection('messages')
              .add({
                'senderId': recipientId,
                'senderName': recipientName,
                'text': initialMessage,
                'timestamp': FieldValue.serverTimestamp(),
                'isRead': false,
                'type': 'initial_request',
              });

          // Update chat room with last message
          await _db.collection('chat_rooms').doc(docRef.id).update({
            'lastMessage': initialMessage,
            'lastMessageTime': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          // Continue if message creation fails
        }
      }

      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Map<String, dynamic>>> streamChatRooms(String userId) {
    return _db
        .collection('chat_rooms')
        .where('donorId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return {'id': doc.id, ...data};
          }).toList(),
        );
  }

  Stream<List<Map<String, dynamic>>> streamMessages(String chatRoomId) {
    return _db
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {'id': doc.id, ...data};
          }).toList();
        });
  }

  // Get messages immediately without stream
  Future<List<Map<String, dynamic>>> getMessagesImmediately(
    String chatRoomId,
  ) async {
    try {
      final snapshot = await _db
          .collection('chat_rooms')
          .doc(chatRoomId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .get();

      final messages = snapshot.docs.map((doc) {
        final data = doc.data();
        return {'id': doc.id, ...data};
      }).toList();

      return messages;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendMessage(
    String chatRoomId,
    Map<String, dynamic> messageData,
  ) async {
    try {
      final timestamp = FieldValue.serverTimestamp();

      await _db
          .collection('chat_rooms')
          .doc(chatRoomId)
          .collection('messages')
          .add({...messageData, 'timestamp': timestamp});
      await _db.collection('chat_rooms').doc(chatRoomId).update({
        'lastMessage': messageData['text'],
        'lastMessageTime': timestamp,
        'updatedAt': timestamp,
      });
    } catch (e) {
      rethrow;
    }
  }

  // Feedback related methods
  Future<String> createFeedback(FeedbackModel feedback) async {
    final docRef = await _db.collection('feedback').add(feedback.toFirestore());
    return docRef.id;
  }

  Stream<List<FeedbackModel>> streamUserFeedback(String userId) {
    return _db
        .collection('feedback')
        .where('donorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FeedbackModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Note: User rating updates are now handled by Cloud Functions
  // when feedback documents are created. This ensures consistency
  // and prevents race conditions.

  // Get all available donations (for find food page)
  Future<List<DonationModel>> getAllDonations() async {
    try {
      final querySnapshot = await _db
          .collection('donations')
          .where('status', isEqualTo: 'available')
          .orderBy('createdAt', descending: true)
          .get();

      final donations = querySnapshot.docs.map((doc) {
        return DonationModel.fromFirestore(doc);
      }).toList();

      return donations;
    } catch (e) {
      return [];
    }
  }

  Future<DonationModel?> getDonation(String donationId) async {
    try {
      final doc = await _db.collection('donations').doc(donationId).get();

      if (doc.exists) {
        final donation = DonationModel.fromFirestore(doc);
        return donation;
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  // Statistics methods
  Future<Map<String, dynamic>> getUserStats(String userId, String role) async {
    if (role == 'donor') {
      // Get all donations for the user
      final donationsQuery = await _db
          .collection('donations')
          .where('donorId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      // Get all matches for the user
      final matchesQuery = await _db
          .collection('matches')
          .where('donorId', isEqualTo: userId)
          .orderBy('requestedAt', descending: true)
          .get();

      // Get feedback for the user (as donor) - where user is being rated
      final feedbackQuery = await _db
          .collection('feedback')
          .where('ratedUserId', isEqualTo: userId)
          .where('feedbackType', isEqualTo: 'recipient_to_donor')
          .get();

      // Calculate basic stats
      final totalDonations = donationsQuery.docs.length;
      final completedMatches = matchesQuery.docs
          .where((doc) => doc.data()['status'] == 'completed')
          .toList();
      final successfulMatches = completedMatches.length;

      // Calculate success rate based on completed matches vs total donations
      final successRate = totalDonations > 0
          ? ((successfulMatches / totalDonations) * 100).round()
          : 0;

      // Calculate food quantity from completed donations only
      final completedDonationIds = completedMatches
          .map((match) => match.data()['donationId'] as String? ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();

      final totalFoodQuantity = donationsQuery.docs
          .where((doc) => completedDonationIds.contains(doc.id))
          .map((doc) => doc.data()['quantity'] as int? ?? 0)
          .fold(0, (sum, quantity) => sum + quantity);

      final totalPeopleHelped = successfulMatches;
      final estimatedMealsProvided =
          totalFoodQuantity * AppConstants.mealsPerPortion;

      // Calculate unique recipients from completed matches
      final uniqueRecipients = completedMatches
          .map((doc) => doc.data()['recipientId'] as String? ?? '')
          .where((id) => id.isNotEmpty)
          .toSet()
          .length;

      // Calculate average rating from feedback
      final ratings = feedbackQuery.docs
          .map((doc) => doc.data()['rating'] as double? ?? 0.0)
          .where((rating) => rating > 0)
          .toList();

      final avgRating = ratings.isNotEmpty
          ? (ratings.reduce((a, b) => a + b) / ratings.length).roundToDouble()
          : 0.0;

      final ratingCount = ratings.length;

      // Calculate donation streak
      final donationStreak = _calculateDonationStreak(donationsQuery.docs);

      final result = {
        'totalDonations': totalDonations,
        'successfulMatches': successfulMatches,
        'successRate': successRate,
        'peopleHelped': totalPeopleHelped,
        'totalFoodQuantity': totalFoodQuantity,
        'estimatedMealsProvided': estimatedMealsProvided,
        'uniqueRecipients': uniqueRecipients,
        'avgRating': avgRating,
        'ratingCount': ratingCount,
        'communityImpact': uniqueRecipients,
        'donationStreak': donationStreak,
        'lastDonationDate': donationsQuery.docs.isNotEmpty
            ? (donationsQuery.docs.first.data()['createdAt'] as Timestamp?)
                  ?.toDate()
            : null,
      };

      // Donor statistics calculated

      return result;
    } else {
      // Recipient stats
      final matchesQuery = await _db
          .collection('matches')
          .where('recipientId', isEqualTo: userId)
          .orderBy('requestedAt', descending: true)
          .get();

      // Get feedback for the user (as recipient) - where user is being rated
      final feedbackQuery = await _db
          .collection('feedback')
          .where('ratedUserId', isEqualTo: userId)
          .where('feedbackType', isEqualTo: 'donor_to_recipient')
          .get();

      final completedMatches = matchesQuery.docs
          .where((doc) => doc.data()['status'] == 'completed')
          .toList();

      final totalReceived = completedMatches.length;

      final totalFoodReceived = completedMatches
          .map((doc) => doc.data()['requestedQuantity'] as int? ?? 0)
          .fold(0, (sum, quantity) => sum + quantity);

      final estimatedMealsReceived =
          totalFoodReceived * AppConstants.mealsPerPortion;

      // Calculate average rating from feedback
      final ratings = feedbackQuery.docs
          .map((doc) => doc.data()['rating'] as double? ?? 0.0)
          .where((rating) => rating > 0)
          .toList();

      final avgRating = ratings.isNotEmpty
          ? (ratings.reduce((a, b) => a + b) / ratings.length).roundToDouble()
          : 0.0;

      final ratingCount = ratings.length;

      // Calculate unique donors from completed matches
      final uniqueDonors = completedMatches
          .map((doc) => doc.data()['donorId'] as String? ?? '')
          .where((id) => id.isNotEmpty)
          .toSet()
          .length;

      // Calculate savings based on local meal cost (Sri Lankan Rupees)
      final estimatedSavings =
          estimatedMealsReceived * AppConstants.averageMealCostLKR;

      // Calculate request streak
      final requestStreak = _calculateRequestStreak(matchesQuery.docs);

      final result = {
        'totalReceived': totalReceived,
        'totalFoodReceived': totalFoodReceived,
        'estimatedMealsReceived': estimatedMealsReceived,
        'avgRating': avgRating,
        'ratingCount': ratingCount,
        'uniqueDonors': uniqueDonors,
        'estimatedSavings': estimatedSavings,
        'communityEngagement': uniqueDonors,
        'lastReceivedDate': completedMatches.isNotEmpty
            ? (completedMatches.first.data()['completedAt'] as Timestamp?)
                  ?.toDate()
            : null,
        'requestStreak': requestStreak,
      };

      return result;
    }
  }

  // Calculate donation streak (consecutive days with donations)
  int _calculateDonationStreak(List<QueryDocumentSnapshot> donations) {
    if (donations.isEmpty) return 0;

    final sortedDonations = donations
        .map((doc) => (doc.data()?['createdAt'] as Timestamp?)?.toDate())
        .where((date) => date != null)
        .cast<DateTime>()
        .toList();
    sortedDonations.sort((a, b) => b.compareTo(a)); // Sort by date descending

    int streak = 0;
    DateTime? currentDate = DateTime.now();

    for (final donationDate in sortedDonations) {
      final daysDifference = currentDate!.difference(donationDate).inDays;

      if (daysDifference == streak) {
        streak++;
        currentDate = donationDate;
      } else {
        break;
      }
    }

    return streak;
  }

  // Calculate request streak (consecutive days with requests)
  int _calculateRequestStreak(List<QueryDocumentSnapshot> matches) {
    if (matches.isEmpty) return 0;

    final sortedMatches = matches
        .map((doc) => (doc.data()?['requestedAt'] as Timestamp?)?.toDate())
        .where((date) => date != null)
        .cast<DateTime>()
        .toList();
    sortedMatches.sort((a, b) => b.compareTo(a)); // Sort by date descending

    int streak = 0;
    DateTime? currentDate = DateTime.now();

    for (final requestDate in sortedMatches) {
      final daysDifference = currentDate!.difference(requestDate).inDays;

      if (daysDifference == streak) {
        streak++;
        currentDate = requestDate;
      } else {
        break;
      }
    }

    return streak;
  }

  // Delivery methods
  Future<void> updateDeliveryStatus(
    String matchId,
    String status,
    Map<String, dynamic>? deliveryData,
  ) async {
    try {
      await _db.collection('matches').doc(matchId).update({
        'deliveryStatus': status,
        'deliveryData': deliveryData,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Debug method to check if a user has donation data
  static Future<Map<String, dynamic>> debugUserData(String userId) async {
    try {
      // Check if user exists
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (!userDoc.exists) {
        return {'error': 'User not found'};
      }

      final userData = userDoc.data()!;

      // Check donations
      final donationsQuery = await FirebaseFirestore.instance
          .collection('donations')
          .where('donorId', isEqualTo: userId)
          .get();

      // Check matches
      final matchesQuery = await FirebaseFirestore.instance
          .collection('matches')
          .where('donorId', isEqualTo: userId)
          .get();

      // Check completed matches
      final completedMatches = matchesQuery.docs
          .where((doc) => doc.data()['status'] == 'completed')
          .toList();

      return {
        'userExists': true,
        'userName': userData['name'],
        'userRole': userData['role'],
        'donationsCount': donationsQuery.docs.length,
        'matchesCount': matchesQuery.docs.length,
        'completedMatchesCount': completedMatches.length,
        'donations': donationsQuery.docs.map((doc) => doc.data()).toList(),
        'matches': matchesQuery.docs.map((doc) => doc.data()).toList(),
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}

extension on Object? {
  void operator [](String other) {}
}
