import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../config/app_config.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  String? _role; // 'donor' or 'recipient'
  bool _isLoading = false;

  UserModel? get user => _user;
  String? get role => _role;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  void setRole(String role) {
    _role = role;
    notifyListeners();
  }

  void setUser(UserModel? user) {
    _user = user;
    if (user != null) {
      _role = user.role;
    }
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> loadUser(String uid) async {
    try {
      setLoading(true);
      final user = await DatabaseService().getUser(uid);
      setUser(user);
    } catch (e) {
      AppLogger.error('Failed to load user data', e);
    } finally {
      setLoading(false);
    }
  }

  Future<void> updateUser(Map<String, dynamic> data) async {
    if (_user == null) return;

    try {
      setLoading(true);
      await DatabaseService().updateUser(_user!.id, data);

      // Update local user data
      _user = _user!.copyWith(
        name: data['name'] ?? _user!.name,
        email: data['email'] ?? _user!.email,
        phoneNumber: data['phoneNumber'] ?? _user!.phoneNumber,
        address: data['address'] ?? _user!.address,
        bio: data['bio'] ?? _user!.bio,
        profileImageUrl: data['profileImageUrl'] ?? _user!.profileImageUrl,
        updatedAt: DateTime.now(),
      );

      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  Future<void> updateProfileImage(String imageUrl) async {
    if (_user == null) return;

    try {
      await DatabaseService().updateUser(_user!.id, {
        'profileImageUrl': imageUrl,
        'updatedAt': DateTime.now(),
      });

      _user = _user!.copyWith(
        profileImageUrl: imageUrl,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void clearUser() {
    _user = null;
    _role = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await AuthService().signOut();
      clearUser();
    } catch (e) {
      rethrow;
    }
  }
}
