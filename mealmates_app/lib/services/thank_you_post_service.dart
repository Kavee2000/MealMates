import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/thank_you_post.dart';

enum LoadingState { idle, loading, loaded, error }

class ThankYouPostService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _postsCollection = 'thank_you_posts';
  static const String _sharingRequestsCollection = 'post_sharing_requests';

  // Caching and state management
  static final Map<String, List<ThankYouPost>> _postsCache = {};
  static final Map<String, DateTime> _lastLoadTime = {};
  static final Map<String, LoadingState> _loadingStates = {};
  static const Duration cacheValidDuration = Duration(minutes: 5);

  // Singleton instance
  static final ThankYouPostService _instance = ThankYouPostService._internal();
  factory ThankYouPostService() => _instance;
  ThankYouPostService._internal();

  // Helper methods for caching
  static bool _shouldRefresh(String key) {
    final lastLoad = _lastLoadTime[key];
    return lastLoad == null ||
        DateTime.now().difference(lastLoad) > cacheValidDuration;
  }

  static bool _isLoading(String key) {
    return _loadingStates[key] == LoadingState.loading;
  }

  static void _setLoadingState(String key, LoadingState state) {
    _loadingStates[key] = state;
  }

  static void _updateCache(String key, List<ThankYouPost> posts) {
    _postsCache[key] = posts;
    _lastLoadTime[key] = DateTime.now();
  }

  static List<ThankYouPost>? _getCachedPosts(String key) {
    if (!_shouldRefresh(key) && _postsCache.containsKey(key)) {
      return _postsCache[key];
    }
    return null;
  }

  static void _invalidateCache(String key) {
    _postsCache.remove(key);
    _lastLoadTime.remove(key);
    _loadingStates.remove(key);
  }

  static void clearAllCache() {
    _postsCache.clear();
    _lastLoadTime.clear();
    _loadingStates.clear();
  }

  /// Create a new thank you post
  static Future<String?> createThankYouPost({
    required String recipientId,
    required String recipientName,
    required String recipientProfileImage,
    required String donorId,
    required String donorName,
    required String donationId,
    required String title,
    required String message,
    required List<String> imageUrls, // Pre-uploaded image URLs
  }) async {
    try {
      final postId = const Uuid().v4();

      final thankYouPost = ThankYouPost(
        id: postId,
        recipientId: recipientId,
        recipientName: recipientName,
        recipientProfileImage: recipientProfileImage,
        donorId: donorId,
        donorName: donorName,
        donationId: donationId,
        title: title,
        message: message,
        imageUrls: imageUrls,
        createdAt: DateTime.now(),
        status: ThankYouPostStatus.shared, // Automatically shared
        isSharedOnDonorProfile: true, // Automatically share on donor profile
      );

      final postData = thankYouPost.toMap();

      await _firestore.collection(_postsCollection).doc(postId).set(postData);

      // Invalidate cache for both recipient and donor
      _invalidateCache('recipient_$recipientId');
      _invalidateCache('donor_$donorId');

      // Automatically share on both recipient and donor profiles

      return postId;
    } catch (e) {
      return null;
    }
  }

  /// Get thank you posts by recipient ID
  static Future<List<ThankYouPost>> getPostsByRecipient(
    String recipientId,
  ) async {
    final cacheKey = 'recipient_$recipientId';

    // Check cache first
    final cachedPosts = _getCachedPosts(cacheKey);
    if (cachedPosts != null) {
      return cachedPosts;
    }

    // Prevent duplicate loading
    if (_isLoading(cacheKey)) {
      return [];
    }

    try {
      _setLoadingState(cacheKey, LoadingState.loading);

      final querySnapshot = await _firestore
          .collection(_postsCollection)
          .where('recipientId', isEqualTo: recipientId)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(const Duration(seconds: 10));

      final posts = querySnapshot.docs
          .map((doc) => ThankYouPost.fromMap(doc.data()))
          .toList();

      // Update cache
      _updateCache(cacheKey, posts);
      _setLoadingState(cacheKey, LoadingState.loaded);

      return posts;
    } catch (e) {
      _setLoadingState(cacheKey, LoadingState.error);
      return [];
    }
  }

  /// Get thank you posts shared on donor profile
  static Future<List<ThankYouPost>> getPostsByDonor(String donorId) async {
    final cacheKey = 'donor_$donorId';

    // Check cache first
    final cachedPosts = _getCachedPosts(cacheKey);
    if (cachedPosts != null) {
      return cachedPosts;
    }

    // Prevent duplicate loading
    if (_isLoading(cacheKey)) {
      return [];
    }

    try {
      _setLoadingState(cacheKey, LoadingState.loading);

      final querySnapshot = await _firestore
          .collection(_postsCollection)
          .where('donorId', isEqualTo: donorId)
          .where('isSharedOnDonorProfile', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(const Duration(seconds: 10));

      final posts = querySnapshot.docs
          .map((doc) => ThankYouPost.fromMap(doc.data()))
          .toList();

      // Update cache
      _updateCache(cacheKey, posts);
      _setLoadingState(cacheKey, LoadingState.loaded);

      return posts;
    } catch (e) {
      _setLoadingState(cacheKey, LoadingState.error);
      return [];
    }
  }

  /// Get all thank you posts (for admin or general viewing)
  static Future<List<ThankYouPost>> getAllPosts() async {
    try {
      final querySnapshot = await _firestore
          .collection(_postsCollection)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ThankYouPost.fromMap(doc.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Request to share a post on donor's profile
  static Future<String?> requestPostSharing({
    required String postId,
    required String recipientId,
    required String donorId,
    required String message,
  }) async {
    try {
      final requestId = const Uuid().v4();

      final request = PostSharingRequest(
        id: requestId,
        postId: postId,
        recipientId: recipientId,
        donorId: donorId,
        message: message,
        requestedAt: DateTime.now(),
        status: PostSharingRequestStatus.pending,
      );

      await _firestore
          .collection(_sharingRequestsCollection)
          .doc(requestId)
          .set(request.toMap());

      // Update the post with the sharing request ID
      await _firestore.collection(_postsCollection).doc(postId).update({
        'sharingRequestId': requestId,
        'status': ThankYouPostStatus.pending.toString(),
      });

      return requestId;
    } catch (e) {
      return null;
    }
  }

  /// Get sharing requests for a donor
  static Future<List<PostSharingRequest>> getSharingRequestsForDonor(
    String donorId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_sharingRequestsCollection)
          .where('donorId', isEqualTo: donorId)
          .where(
            'status',
            isEqualTo: PostSharingRequestStatus.pending.toString(),
          )
          .orderBy('requestedAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => PostSharingRequest.fromMap(doc.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get sharing requests by recipient
  static Future<List<PostSharingRequest>> getSharingRequestsByRecipient(
    String recipientId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_sharingRequestsCollection)
          .where('recipientId', isEqualTo: recipientId)
          .orderBy('requestedAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => PostSharingRequest.fromMap(doc.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Approve a sharing request
  static Future<bool> approveSharingRequest(String requestId) async {
    try {
      // Update the request status
      await _firestore
          .collection(_sharingRequestsCollection)
          .doc(requestId)
          .update({
            'status': PostSharingRequestStatus.approved.toString(),
            'respondedAt': Timestamp.fromDate(DateTime.now()),
          });

      // Get the request to find the post
      final requestDoc = await _firestore
          .collection(_sharingRequestsCollection)
          .doc(requestId)
          .get();

      if (requestDoc.exists) {
        final request = PostSharingRequest.fromMap(requestDoc.data()!);

        // Update the post to be shared on donor profile
        await _firestore
            .collection(_postsCollection)
            .doc(request.postId)
            .update({
              'isSharedOnDonorProfile': true,
              'status': ThankYouPostStatus.shared.toString(),
            });

        // Invalidate cache for both recipient and donor
        _invalidateCache('recipient_${request.recipientId}');
        _invalidateCache('donor_${request.donorId}');
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Reject a sharing request
  static Future<bool> rejectSharingRequest(String requestId) async {
    try {
      // Update the request status
      await _firestore
          .collection(_sharingRequestsCollection)
          .doc(requestId)
          .update({
            'status': PostSharingRequestStatus.rejected.toString(),
            'respondedAt': Timestamp.fromDate(DateTime.now()),
          });

      // Get the request to find the post
      final requestDoc = await _firestore
          .collection(_sharingRequestsCollection)
          .doc(requestId)
          .get();

      if (requestDoc.exists) {
        final request = PostSharingRequest.fromMap(requestDoc.data()!);

        // Update the post status
        await _firestore
            .collection(_postsCollection)
            .doc(request.postId)
            .update({'status': ThankYouPostStatus.rejected.toString()});

        // Invalidate cache for recipient
        _invalidateCache('recipient_${request.recipientId}');
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Delete a thank you post
  static Future<bool> deletePost(String postId) async {
    try {
      // Get the post to find associated images
      final postDoc = await _firestore
          .collection(_postsCollection)
          .doc(postId)
          .get();

      if (postDoc.exists) {
        final post = ThankYouPost.fromMap(postDoc.data()!);

        // Note: ImageBB doesn't provide delete API, images will remain on their servers
        // This is acceptable for thank you posts as they are meant to be permanent

        // Delete any associated sharing requests
        if (post.sharingRequestId != null) {
          await _firestore
              .collection(_sharingRequestsCollection)
              .doc(post.sharingRequestId)
              .delete();
        }
      }

      // Delete the post
      await _firestore.collection(_postsCollection).doc(postId).delete();

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get a specific thank you post
  static Future<ThankYouPost?> getPost(String postId) async {
    try {
      final doc = await _firestore
          .collection(_postsCollection)
          .doc(postId)
          .get();

      if (doc.exists) {
        return ThankYouPost.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get posts by donation ID
  static Future<List<ThankYouPost>> getPostsByDonation(
    String donationId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_postsCollection)
          .where('donationId', isEqualTo: donationId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ThankYouPost.fromMap(doc.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Stream of thank you posts by recipient
  static Stream<List<ThankYouPost>> getPostsByRecipientStream(
    String recipientId,
  ) {
    return _firestore
        .collection(_postsCollection)
        .where('recipientId', isEqualTo: recipientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ThankYouPost.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Stream of thank you posts by donor
  static Stream<List<ThankYouPost>> getPostsByDonorStream(String donorId) {
    return _firestore
        .collection(_postsCollection)
        .where('donorId', isEqualTo: donorId)
        .where('isSharedOnDonorProfile', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ThankYouPost.fromMap(doc.data()))
              .toList(),
        );
  }
}
