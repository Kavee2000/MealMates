import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import '../models/advertisement_model.dart';

class AdvertisementProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();

  List<AdvertisementModel> _advertisements = [];
  List<AdvertisementModel> _userAdvertisements = [];
  bool _isLoading = false;
  String? _error;

  List<AdvertisementModel> get advertisements => _advertisements;
  List<AdvertisementModel> get userAdvertisements => _userAdvertisements;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all advertisements
  Future<void> loadAdvertisements() async {
    _setLoading(true);
    _error = null;

    try {
      // Use a timeout to prevent infinite waiting
      await _databaseService
          .streamAdvertisements(status: 'active')
          .timeout(const Duration(seconds: 5))
          .first
          .then((ads) {
            _advertisements = ads;
            // Use Future.microtask to avoid calling notifyListeners during build
            Future.microtask(() => notifyListeners());
          });
    } catch (e) {
      _error = e.toString();
      _advertisements = [];
      // Use Future.microtask to avoid calling notifyListeners during build
      Future.microtask(() => notifyListeners());
    } finally {
      _setLoading(false);
    }
  }

  // Get featured advertisements
  List<AdvertisementModel> getFeaturedAdvertisements() {
    return _advertisements.take(5).toList();
  }

  // Load user's advertisements
  Future<void> loadUserAdvertisements(String userId) async {
    _setLoading(true);
    _error = null;

    try {
      await for (final ads in _databaseService.streamAdvertisements()) {
        _userAdvertisements = ads.where((ad) => ad.donorId == userId).toList();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Create new advertisement
  Future<String?> createAdvertisement(AdvertisementModel advertisement) async {
    _error = null;

    try {
      final adId = await _databaseService.createAdvertisement(advertisement);
      // Add to user advertisements list
      _userAdvertisements.add(advertisement.copyWith(id: adId));
      notifyListeners();
      return adId;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Update advertisement
  Future<void> updateAdvertisement(
    String advertisementId,
    Map<String, dynamic> data,
  ) async {
    _error = null;

    try {
      await _databaseService.updateAdvertisement(advertisementId, data);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Delete advertisement
  Future<void> deleteAdvertisement(String advertisementId) async {
    _error = null;

    try {
      await _databaseService.deleteAdvertisement(advertisementId);

      // Remove from lists
      _userAdvertisements.removeWhere((ad) => ad.id == advertisementId);
      _advertisements.removeWhere((ad) => ad.id == advertisementId);

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Get advertisement by ID
  AdvertisementModel? getAdvertisementById(String id) {
    try {
      return _advertisements.firstWhere((ad) => ad.id == id);
    } catch (e) {
      return null;
    }
  }

  // Filter advertisements by category
  List<AdvertisementModel> getAdvertisementsByCategory(String category) {
    return _advertisements.where((ad) => ad.category == category).toList();
  }

  // Filter advertisements by price range
  List<AdvertisementModel> getAdvertisementsByPriceRange(
    double minPrice,
    double maxPrice,
  ) {
    return _advertisements
        .where((ad) => ad.price >= minPrice && ad.price <= maxPrice)
        .toList();
  }

  // Get recent advertisements
  List<AdvertisementModel> getRecentAdvertisements() {
    return _advertisements.take(10).toList();
  }

  // Search advertisements by query
  List<AdvertisementModel> searchAdvertisements(String query) {
    if (query.isEmpty) {
      return _advertisements;
    }

    final lowercaseQuery = query.toLowerCase();
    return _advertisements.where((ad) {
      return ad.title.toLowerCase().contains(lowercaseQuery) ||
          ad.description.toLowerCase().contains(lowercaseQuery) ||
          ad.category.toLowerCase().contains(lowercaseQuery) ||
          ad.location.toLowerCase().contains(lowercaseQuery) ||
          (ad.businessName?.toLowerCase().contains(lowercaseQuery) ?? false) ||
          (ad.tags?.any((tag) => tag.toLowerCase().contains(lowercaseQuery)) ??
              false);
    }).toList();
  }

  // Increment views
  Future<void> incrementViews(String advertisementId) async {
    try {
      await _databaseService.incrementAdvertisementViews(advertisementId);

      // Update in lists
      final userIndex = _userAdvertisements.indexWhere(
        (ad) => ad.id == advertisementId,
      );
      if (userIndex != -1) {
        _userAdvertisements[userIndex] = _userAdvertisements[userIndex]
            .copyWith(views: _userAdvertisements[userIndex].views + 1);
      }

      final allIndex = _advertisements.indexWhere(
        (ad) => ad.id == advertisementId,
      );
      if (allIndex != -1) {
        _advertisements[allIndex] = _advertisements[allIndex].copyWith(
          views: _advertisements[allIndex].views + 1,
        );
      }

      notifyListeners();
    } catch (e) {
      // Handle error silently for view increment
      // Error logged silently in production
    }
  }

  // Increment clicks
  Future<void> incrementClicks(String advertisementId) async {
    try {
      await _databaseService.incrementAdvertisementClicks(advertisementId);

      // Update in lists
      final userIndex = _userAdvertisements.indexWhere(
        (ad) => ad.id == advertisementId,
      );
      if (userIndex != -1) {
        _userAdvertisements[userIndex] = _userAdvertisements[userIndex]
            .copyWith(clicks: _userAdvertisements[userIndex].clicks + 1);
      }

      final allIndex = _advertisements.indexWhere(
        (ad) => ad.id == advertisementId,
      );
      if (allIndex != -1) {
        _advertisements[allIndex] = _advertisements[allIndex].copyWith(
          clicks: _advertisements[allIndex].clicks + 1,
        );
      }

      notifyListeners();
    } catch (e) {
      // Handle error silently for click increment
      // Error logged silently in production
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearAdvertisements() {
    _advertisements = [];
    _userAdvertisements = [];
    notifyListeners();
  }
}
