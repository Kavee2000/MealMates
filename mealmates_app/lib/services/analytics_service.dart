import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // Rating system events
  static Future<void> logRatingSubmitted({
    required String matchId,
    required String donorId,
    required String recipientId,
    required double rating,
    required String userRole, // 'donor' or 'recipient'
  }) async {
    await _analytics.logEvent(
      name: 'rating_submitted',
      parameters: {
        'match_id': matchId,
        'donor_id': donorId,
        'recipient_id': recipientId,
        'rating': rating,
        'user_role': userRole,
        'rating_category': _getRatingCategory(rating),
      },
    );
  }

  static Future<void> logRatingDialogOpened({
    required String matchId,
    required String userRole,
  }) async {
    await _analytics.logEvent(
      name: 'rating_dialog_opened',
      parameters: {'match_id': matchId, 'user_role': userRole},
    );
  }

  static Future<void> logRatingDialogCancelled({
    required String matchId,
    required String userRole,
  }) async {
    await _analytics.logEvent(
      name: 'rating_dialog_cancelled',
      parameters: {'match_id': matchId, 'user_role': userRole},
    );
  }

  static Future<void> logRatingError({
    required String matchId,
    required String error,
    required String userRole,
  }) async {
    await _analytics.logEvent(
      name: 'rating_error',
      parameters: {'match_id': matchId, 'error': error, 'user_role': userRole},
    );
  }

  // Helper method to categorize ratings
  static String _getRatingCategory(double rating) {
    if (rating >= 4.5) return 'excellent';
    if (rating >= 3.5) return 'good';
    if (rating >= 2.5) return 'average';
    if (rating >= 1.5) return 'poor';
    return 'very_poor';
  }

  // User engagement events
  static Future<void> logUserRated({
    required String userId,
    required double newAverageRating,
    required int totalRatings,
  }) async {
    await _analytics.logEvent(
      name: 'user_rated',
      parameters: {
        'user_id': userId,
        'new_average_rating': newAverageRating,
        'total_ratings': totalRatings,
        'rating_tier': _getRatingTier(newAverageRating),
      },
    );
  }

  static String _getRatingTier(double rating) {
    if (rating >= 4.5) return 'excellent';
    if (rating >= 4.0) return 'very_good';
    if (rating >= 3.5) return 'good';
    if (rating >= 3.0) return 'average';
    if (rating >= 2.5) return 'below_average';
    return 'poor';
  }
}
