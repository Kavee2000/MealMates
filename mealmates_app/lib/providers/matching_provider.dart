// =============================================================================
// MATCHING PROVIDER - DONOR-RECIPIENT MATCHING SYSTEM
// =============================================================================
// This provider manages the matching system between donors and recipients,
// handling match creation, status updates, and real-time notifications.
//
// KEY FEATURES:
// - Match creation and management
// - Real-time match status updates
// - Notification handling for matches
// - Cache management for performance
// - Error handling and loading states
//
// MATCHING FLOW:
// 1. Recipient requests a donation
// 2. Match is created with 'pending' status
// 3. Donor receives notification
// 4. Donor accepts/rejects the match
// 5. Status updates and notifications sent
// 6. Match completion tracking
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Cache duration: Line 17 (change Duration(minutes: 5) to different time)
// - Match statuses: Lines 80, 100 (change 'accepted' to 'approved', etc.)
// - Notification text: Lines 52, 88 (change notification messages)
// - Error messages: Lines 65, 120 (change error text)
// - Add new statuses: Add new match status types
// =============================================================================

import 'package:flutter/foundation.dart';
import '../models/match_model.dart';
import '../models/feedback_model.dart';
import '../services/database_service.dart';
import '../services/analytics_service.dart';

enum LoadingState { idle, loading, loaded, error }

class MatchingProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();

  List<MatchModel> _donorMatches = [];
  List<MatchModel> _recipientMatches = [];
  LoadingState _state = LoadingState.idle;
  String? _error;
  DateTime? _lastLoadTime;
  static const Duration cacheValidDuration = Duration(
    minutes: 5,
  ); // VIVA TIP: CHANGE THIS - Cache duration (can change to 10, 15, 30 minutes)

  List<MatchModel> get donorMatches => _donorMatches;
  List<MatchModel> get recipientMatches => _recipientMatches;
  bool get isLoading => _state == LoadingState.loading;
  String? get error => _error;
  LoadingState get state => _state;

  bool _shouldRefresh() {
    return _lastLoadTime == null ||
        DateTime.now().difference(_lastLoadTime!) > cacheValidDuration;
  }

  // Stream donor matches
  Stream<List<MatchModel>> streamDonorMatches(String donorId) {
    return _databaseService.streamDonorMatches(donorId);
  }

  // Stream recipient matches
  Stream<List<MatchModel>> streamRecipientMatches(String recipientId) {
    return _databaseService.streamRecipientMatches(recipientId);
  }

  // Create new match (request donation)
  Future<String?> createMatch(MatchModel match) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      // Create the match in database
      final matchId = await _databaseService.createMatch(match);

      // Send notification to donor
      try {
        await _databaseService.sendDonationRequestNotification(
          match.donorId,
          match.recipientName,
          match.foodName,
        );
      } catch (notificationError) {
        // Don't fail the entire operation if notification fails
      }

      _state = LoadingState.loaded;
      notifyListeners();
      return matchId;
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
      return null;
    }
  }

  // Accept match (donor accepts request)
  Future<void> acceptMatch(String matchId) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      await _databaseService.updateMatch(matchId, {
        'status': 'accepted',
        'respondedAt': DateTime.now(),
      });

      // Get match details for notification
      final match = _donorMatches.firstWhere((m) => m.id == matchId);

      // Send notification to recipient
      await _databaseService.sendMatchStatusNotification(
        match.recipientId,
        match.donorName,
        'accepted',
        match.foodName,
      );

      // Update the local match status
      final matchIndex = _donorMatches.indexWhere((m) => m.id == matchId);
      if (matchIndex != -1) {
        _donorMatches[matchIndex] = _donorMatches[matchIndex].copyWith(
          status: 'accepted',
          respondedAt: DateTime.now(),
        );
      }

      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  // Decline match (donor declines request)
  Future<void> declineMatch(String matchId) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      await _databaseService.updateMatch(matchId, {
        'status': 'declined',
        'respondedAt': DateTime.now(),
      });

      // Get match details for notification
      final match = _donorMatches.firstWhere((m) => m.id == matchId);

      // Send notification to recipient
      await _databaseService.sendMatchStatusNotification(
        match.recipientId,
        match.donorName,
        'declined',
        match.foodName,
      );

      // Update the local match status
      final matchIndex = _donorMatches.indexWhere((m) => m.id == matchId);
      if (matchIndex != -1) {
        _donorMatches[matchIndex] = _donorMatches[matchIndex].copyWith(
          status: 'declined',
          respondedAt: DateTime.now(),
        );
      }

      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  // Complete match
  Future<void> completeMatch(String matchId) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      // Update match status
      await _databaseService.updateMatch(matchId, {
        'status': 'completed',
        'completedAt': DateTime.now(),
      });

      // Get match details for impact tracking
      final match = _donorMatches.firstWhere((m) => m.id == matchId);

      // Update donation status to completed
      await _databaseService.updateDonation(match.donationId, {
        'status': 'completed',
        'completedAt': DateTime.now(),
      });

      // Update donor impact
      final donorStats = await _databaseService.getUserStats(
        match.donorId,
        'donor',
      );
      await _databaseService.updateDonorImpact(match.donorId, donorStats);

      // Update recipient impact
      final recipientStats = await _databaseService.getUserStats(
        match.recipientId,
        'recipient',
      );
      await _databaseService.updateRecipientImpact(
        match.recipientId,
        recipientStats,
      );

      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  // Cancel match
  Future<void> cancelMatch(String matchId) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      await _databaseService.updateMatch(matchId, {
        'status': 'cancelled',
        'respondedAt': DateTime.now(),
      });
      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  // Rate match
  Future<void> rateMatch(String matchId, double rating, String? review) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      await _databaseService.updateMatch(matchId, {
        'rating': rating,
        'review': review,
      });
      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  // Load donor matches
  Future<void> loadDonorMatches(String donorId) async {
    // Check if we should refresh based on cache
    if (!_shouldRefresh() && _state == LoadingState.loaded) {
      return;
    }

    // Prevent loading if already loading
    if (_state == LoadingState.loading) {
      return;
    }
    _state = LoadingState.loading;
    _error = null;
    notifyListeners();

    try {
      // Try using stream first
      try {
        final matches = await _databaseService
            .streamDonorMatches(donorId)
            .first;
        _donorMatches = matches;
        _state = LoadingState.loaded;
        _lastLoadTime = DateTime.now();
      } catch (streamError) {
        // Fallback to direct query
        final matches = await _databaseService.getDonorMatches(donorId);
        _donorMatches = matches;
        _state = LoadingState.loaded;
        _lastLoadTime = DateTime.now();
      }
    } catch (e) {
      _state = LoadingState.error;
      if (e.toString().contains('permission-denied')) {
        _error = 'Permission denied. Please check your Firebase rules.';
      } else if (e.toString().contains('network')) {
        _error = 'Network error. Please check your internet connection.';
      } else {
        _error = 'Failed to load matches: ${e.toString()}';
      }
    } finally {
      notifyListeners();
    }
  }

  // Load recipient matches
  Future<void> loadRecipientMatches(String recipientId) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      // Try using stream first
      try {
        final matches = await _databaseService
            .streamRecipientMatches(recipientId)
            .first;
        _recipientMatches = matches;
      } catch (streamError) {
        // Fallback to direct query
        final matches = await _databaseService.getRecipientMatches(recipientId);
        _recipientMatches = matches;
      }

      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<MatchModel?> getMatch(String matchId) async {
    try {
      final match = await _databaseService.getMatch(matchId);
      return match;
    } catch (e) {
      return null;
    }
  }

  // Edit match (recipient edits their request)
  Future<void> editMatch(String matchId, Map<String, dynamic> data) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      await _databaseService.updateMatch(matchId, {
        ...data,
        'updatedAt': DateTime.now(),
      });
      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  // Delete match (recipient deletes their request)
  Future<void> deleteMatch(String matchId) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      await _databaseService.deleteMatch(matchId);
      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  Future<void> updateMatchWithDelivery(
    String matchId,
    Map<String, dynamic> deliveryData,
  ) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      await _databaseService.updateMatchWithDelivery(matchId, deliveryData);

      // Send notifications to both parties
      final match = await getMatch(matchId);
      if (match != null) {
        await _databaseService.sendDeliveryNotification(
          match.donorId,
          match.recipientName,
          match.foodName,
          deliveryData['deliveryType'] ?? 'delivery',
        );

        await _databaseService.sendDeliveryNotification(
          match.recipientId,
          match.donorName,
          match.foodName,
          deliveryData['deliveryType'] ?? 'delivery',
        );
      }

      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();
    }
  }

  // Rate a user after completing a donation
  Future<void> rateUser(
    String matchId,
    String donorId,
    String donorName,
    String recipientId,
    String recipientName,
    String donationId,
    String foodName,
    String userIdToRate,
    double rating,
    String comment,
  ) async {
    _state = LoadingState.loading;
    notifyListeners();
    _error = null;

    try {
      // Determine feedback type and rated user
      final feedbackType = userIdToRate == donorId
          ? 'recipient_to_donor'
          : 'donor_to_recipient';

      // Create feedback record (Cloud Function will handle rating update)
      final feedback = FeedbackModel(
        id: '', // Will be set by Firestore
        matchId: matchId,
        donorId: donorId,
        donorName: donorName,
        recipientId: recipientId,
        recipientName: recipientName,
        donationId: donationId,
        foodName: foodName,
        rating: rating,
        review: comment.isNotEmpty ? comment : null,
        feedbackType: feedbackType,
        ratedUserId: userIdToRate, // ID of the user being rated
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create feedback - Cloud Function will handle rating update
      await _databaseService.createFeedback(feedback);

      // Log analytics event
      await AnalyticsService.logRatingSubmitted(
        matchId: matchId,
        donorId: donorId,
        recipientId: recipientId,
        rating: rating,
        userRole: userIdToRate == donorId ? 'recipient' : 'donor',
      );

      _state = LoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = LoadingState.loaded;
      notifyListeners();

      // Log error analytics
      await AnalyticsService.logRatingError(
        matchId: matchId,
        error: e.toString(),
        userRole: userIdToRate == donorId ? 'recipient' : 'donor',
      );

      rethrow;
    }
  }
}
