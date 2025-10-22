// =============================================================================
// AUTH PROVIDER - AUTHENTICATION STATE MANAGEMENT
// =============================================================================
// This provider manages all authentication-related state and operations for the
// MealMates application, including user login, registration, role management,
// and session persistence.
//
// KEY RESPONSIBILITIES:
// - User authentication (sign up, sign in, sign out)
// - Role management (donor vs recipient)
// - User session persistence
// - Firebase Auth integration
// - Firestore user data management
// - Error handling and loading states
//
// AUTHENTICATION FLOW:
// 1. User selects role (donor/recipient)
// 2. User provides credentials (email/password)
// 3. Firebase Auth creates/authenticates user
// 4. User data is stored in Firestore
// 5. Role and preferences are saved locally
// 6. App navigates to appropriate dashboard
//
// STATE MANAGEMENT:
// - Uses ChangeNotifier for reactive UI updates
// - Persists critical data in SharedPreferences
// - Syncs with Firebase for real-time updates
// - Handles offline/online scenarios gracefully
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Default role: Line 52 (change 'donor' to 'recipient' or vice versa)
// - Cache duration: Line 17 (change Duration(minutes: 5) to different time)
// - Error messages: Lines 589-604 (change error message text)
// - Validation rules: Lines 538-562 (change validation logic)
// - User data fields: Lines 380-390 (add/remove user fields)
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database_service.dart';
import '../config/app_config.dart';

class AuthProvider extends ChangeNotifier {
  // ===== FIREBASE INSTANCES =====
  // Core Firebase services for authentication and data storage

  /// Firebase Authentication instance for user management
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Firestore instance for user data persistence
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===== AUTHENTICATION STATE VARIABLES =====
  // Internal state that tracks user authentication and preferences

  /// User's selected role: 'donor' or 'recipient'
  String?
  _selectedRole; // VIVA TIP: CHANGE THIS - Default role (can change default to 'donor' or 'recipient')

  /// Current authenticated user from Firebase Auth
  User? _user;

  /// Loading state for async operations
  bool _isLoading = false;

  /// Error message for failed operations
  String? _error;

  /// Public access to user role (legacy compatibility)
  String? get userRole => _selectedRole;

  /// Get user role by email (for looking up other users)
  /// This method is useful for admin functions or user lookups
  ///
  /// Parameters:
  /// - email: Email address of the user to look up
  ///
  /// Returns:
  /// - String role ('donor' or 'recipient') or null if not found
  Future<String?> getUserRoleByEmail(String email) async {
    try {
      return await DatabaseService().getUserRoleByEmail(email);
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
      return await DatabaseService().getUserInfoByEmail(email);
    } catch (e) {
      return null;
    }
  }

  // ===== GETTERS =====
  // Public access to private state variables

  /// Get the user's selected role (donor or recipient)
  String? get selectedRole => _selectedRole;

  /// Get the current authenticated user
  /// Only returns a user if we have explicitly set _user (not from Firebase cache)
  User? get user => _user;

  /// Get the current loading state
  bool get isLoading => _isLoading;

  /// Get the current error message
  String? get error => _error;

  // ===== CONSTRUCTOR =====
  // Initialize the provider and set up any necessary listeners

  AuthProvider() {
    // Initialize the provider safely
    _initializeSafely();

    // Listen to Firebase Auth state changes
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      if (user != null) {
        // Load user role when user is authenticated
        _loadUserRoleFromFirestore();
      } else {
        // Clear role when user is signed out
        _selectedRole = null;
        notifyListeners();
      }
    });
  }

  /// Initialize the AuthProvider safely without blocking the constructor
  void _initializeSafely() {
    // Use Future.microtask to avoid blocking the constructor
    Future.microtask(() async {
      try {
        await _initialize();
      } catch (e) {
        AppLogger.error('Failed to initialize AuthProvider', e);
      }
    });
  }

  /// Initialize the AuthProvider by loading saved role and checking auth state
  Future<void> _initialize() async {
    try {
      _setLoading(true);

      // Check if there's a current user first
      final currentUser = _auth.currentUser;

      if (currentUser != null) {
        _user = currentUser;
        AppLogger.debug('User found during initialization: ${_user?.email}');

        // Load role from SharedPreferences first (user's current selection)
        await loadRole();
        final selectedRole = _selectedRole;
        AppLogger.debug('Role from SharedPreferences: $selectedRole');

        // Then load from Firestore to get the stored role
        await _loadUserRoleFromFirestore();
        final firestoreRole = _selectedRole;
        AppLogger.debug('Role from Firestore: $firestoreRole');

        // If there's a conflict, prioritize SharedPreferences (user's current selection)
        if (selectedRole != null &&
            firestoreRole != null &&
            selectedRole != firestoreRole) {
          AppLogger.debug(
            'Role conflict detected. Prioritizing SharedPreferences: $selectedRole over Firestore: $firestoreRole',
          );
          _selectedRole = selectedRole;
          // Update Firestore with the selected role
          try {
            await _firestore.collection('users').doc(_user!.uid).update({
              'role': selectedRole,
              'updatedAt': FieldValue.serverTimestamp(),
            });
            AppLogger.debug(
              'Updated Firestore with selected role: $selectedRole',
            );
          } catch (e) {
            AppLogger.error('Error updating Firestore with selected role', e);
          }
        }
      } else {
        // No user, ensure clean state
        _user = null;
        _selectedRole = null;
        AppLogger.debug('No user found during initialization');
      }

      AppLogger.debug(
        'Initialization complete. User: ${_user?.email}, Role: $_selectedRole',
      );
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      AppLogger.error('Error during initialization', e);
      _setLoading(false);
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Load user role from Firestore using enhanced methods
  Future<void> _loadUserRoleFromFirestore() async {
    if (_user == null) {
      return;
    }

    try {
      // First try to get role by UID (most efficient)
      final roleByUid = await DatabaseService().getUserRoleByUid(_user!.uid);
      if (roleByUid != null && roleByUid.isNotEmpty) {
        _selectedRole = roleByUid;
        await setRole(roleByUid);
        notifyListeners();
        return;
      }

      // Fallback: try to get role by email
      if (_user!.email != null) {
        final roleByEmail = await DatabaseService().getUserRoleByEmail(
          _user!.email!,
        );
        if (roleByEmail != null && roleByEmail.isNotEmpty) {
          _selectedRole = roleByEmail;
          await setRole(roleByEmail);
          notifyListeners();
          return;
        }
      }

      // If no role found, check if user document exists
      final userDoc = await _firestore
          .collection('users')
          .doc(_user!.uid)
          .get();

      if (userDoc.exists && userDoc.data() != null) {
        final userData = userDoc.data()!;
        final firestoreRole = userData['role']?.toString();

        if (firestoreRole != null && firestoreRole.isNotEmpty) {
          _selectedRole = firestoreRole;
          await setRole(firestoreRole);
          notifyListeners();
        }
      }
    } catch (e) {
      // Error loading role from Firestore
    }
  }

  // ===== ROLE MANAGEMENT METHODS =====
  // Methods for handling user role selection and persistence

  /// Load the user's previously selected role from local storage
  /// This method is called when the app starts to restore user preferences
  Future<void> loadRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _selectedRole = prefs.getString('user_role');
      AppLogger.debug('Loaded role from SharedPreferences: $_selectedRole');
      notifyListeners(); // Notify UI of role change
    } catch (e) {
      AppLogger.error('Error loading role from SharedPreferences', e);
      _selectedRole = null;
      notifyListeners();
    }
  }

  /// Set the user's role and save it to local storage
  /// This is typically called during onboarding or role selection
  Future<void> setRole(String role) async {
    try {
      _selectedRole = role;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', role);
      AppLogger.debug('Role saved to SharedPreferences: $role');
      notifyListeners(); // Notify UI of role change
    } catch (e) {
      AppLogger.error('Error saving role to SharedPreferences', e);
      rethrow; // Re-throw the error so it can be handled
    }
  }

  /// Set the user's role and update both local storage and Firestore
  /// This method ensures role consistency across local and remote storage
  Future<void> setUserRole(String role) async {
    AppLogger.debug('setUserRole called with role: $role');
    _selectedRole = role;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
    AppLogger.debug('Role saved to SharedPreferences: $role');

    // Also update Firestore if user exists for data consistency
    if (_user != null) {
      AppLogger.debug('User exists, updating Firestore with role: $role');
      try {
        // Get current user data to preserve existing fields
        final userDoc = await _firestore
            .collection('users')
            .doc(_user!.uid)
            .get();
        Map<String, dynamic> userData = {};

        if (userDoc.exists) {
          userData = userDoc.data() as Map<String, dynamic>;
          AppLogger.debug('Existing user data from Firestore: $userData');
        }

        // Update with role and preserve existing name
        userData['role'] = role;
        userData['email'] = _user!.email;

        // Only set name if it doesn't exist (don't overwrite existing name)
        if (userData['name'] == null ||
            userData['name'].toString().isEmpty ||
            userData['name'] == 'User') {
          // If name is missing, empty, or just 'User', try to get it from Firebase Auth displayName
          userData['name'] = _user!.displayName ?? 'User';
        }
        userData['updatedAt'] = FieldValue.serverTimestamp();

        AppLogger.debug('Updated user data to save to Firestore: $userData');

        // Save updated user data to Firestore
        await _firestore
            .collection('users')
            .doc(_user!.uid)
            .set(userData, SetOptions(merge: true));
        AppLogger.debug('User data saved to Firestore successfully');
      } catch (e) {
        AppLogger.error('Error saving to Firestore', e);
        // Continue with local storage even if Firestore fails
        // This ensures the app remains functional offline
      }
    } else {
      AppLogger.debug('No user exists, only saved to SharedPreferences');
    }

    notifyListeners(); // Notify UI of role change
  }

  // ===== USER REGISTRATION METHOD =====
  // Handles new user account creation with comprehensive error handling

  /// Create a new user account with email, password, and name
  /// This method handles the complete signup flow including:
  /// - Firebase Auth user creation
  /// - Firestore user document creation
  /// - Role assignment and validation
  /// - Error handling and user feedback
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    _setLoading(true); // Show loading state
    _error = null; // Clear previous errors

    try {
      // Create user account in Firebase Auth
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      _user = result.user;

      // Create user document in Firestore with better error handling
      if (_user != null && _selectedRole != null) {
        try {
          // Prepare user data with all necessary fields
          final userData = {
            'email': email,
            'name': name,
            'role': _selectedRole,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
            'isActive': true,
            'rating': 0.0,
            'totalRatings': 0,
            'isVerified': false,
          };

          await _firestore.collection('users').doc(_user!.uid).set(userData);
        } on FirebaseException catch (e) {
          // Even if Firestore fails, we can still proceed with local storage
          AppLogger.warning('Firestore role update failed: ${e.message}');
        } catch (e) {
          AppLogger.error('Unexpected error updating role in Firestore', e);
        }
      } else {}
    } on FirebaseAuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false); // Hide loading state regardless of outcome
    }
  }

  // ===== USER SIGN IN METHOD =====
  // Handles existing user authentication with comprehensive error handling

  /// Authenticate an existing user with email and password
  /// This method handles the complete signin flow including:
  /// - Firebase Auth authentication
  /// - Firestore user data retrieval
  /// - Role restoration and validation
  /// - Fallback to local storage if Firestore is unavailable
  /// - User document completeness validation
  Future<void> signIn({required String email, required String password}) async {
    _setLoading(true);
    _error = null;
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _user = result.user;
      AppLogger.debug('User signed in: ${_user?.email}, UID: ${_user?.uid}');

      // Load user role with conflict resolution
      if (_user != null) {
        // First, load the current role from SharedPreferences (user's selection)
        await loadRole();
        final selectedRole = _selectedRole;
        AppLogger.debug('Current role from SharedPreferences: $selectedRole');

        try {
          final userDoc = await _firestore
              .collection('users')
              .doc(_user!.uid)
              .get();
          AppLogger.debug('Firestore document exists: ${userDoc.exists}');

          if (userDoc.exists) {
            final userData = userDoc.data() as Map<String, dynamic>;
            AppLogger.debug('User data from Firestore: $userData');
            final firestoreRole = userData['role'];
            AppLogger.debug('Role from Firestore: $firestoreRole');

            // If there's a conflict, prioritize SharedPreferences (user's current selection)
            if (selectedRole != null &&
                firestoreRole != null &&
                selectedRole != firestoreRole) {
              AppLogger.debug(
                'Role conflict detected. Prioritizing SharedPreferences: $selectedRole over Firestore: $firestoreRole',
              );
              _selectedRole = selectedRole;
              // Update Firestore with the selected role
              try {
                await _firestore.collection('users').doc(_user!.uid).update({
                  'role': selectedRole,
                  'updatedAt': FieldValue.serverTimestamp(),
                });
                AppLogger.debug(
                  'Updated Firestore with selected role: $selectedRole',
                );
              } catch (e) {
                AppLogger.error(
                  'Error updating Firestore with selected role',
                  e,
                );
              }
            } else if (firestoreRole != null) {
              // Use Firestore role if no conflict
              _selectedRole = firestoreRole;
              await setRole(_selectedRole!);
              AppLogger.debug('Using Firestore role: $_selectedRole');
            }

            // Ensure user document has all required fields
            await _ensureUserDocumentComplete(userData);
          } else {
            AppLogger.debug(
              'Firestore document not found, using SharedPreferences role',
            );
            // Use SharedPreferences role if no Firestore document
            if (selectedRole != null) {
              _selectedRole = selectedRole;
            }
          }
        } on FirebaseException catch (e) {
          AppLogger.warning('Firebase error, using SharedPreferences role: $e');
          // Use SharedPreferences role if Firestore is unavailable
          if (selectedRole != null) {
            _selectedRole = selectedRole;
          }
        } catch (e) {
          AppLogger.error('General error, using SharedPreferences role', e);
          // Use SharedPreferences role on general error
          if (selectedRole != null) {
            _selectedRole = selectedRole;
          }
        }
      }

      AppLogger.debug('Final role before notifyListeners: $_selectedRole');
      // Notify listeners after role is loaded
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // ===== USER DOCUMENT VALIDATION METHOD =====
  // Ensures that user documents in Firestore contain all required fields
  // This method is called after signin to maintain data consistency

  /// Validate and complete user document with missing required fields
  /// This method checks for common missing fields and adds them:
  /// - Name field (falls back to Firebase Auth displayName)
  /// - Email field (falls back to Firebase Auth email)
  /// - Role field (falls back to selected role or default)
  /// - Timestamp updates for tracking changes
  Future<void> _ensureUserDocumentComplete(
    Map<String, dynamic> userData,
  ) async {
    if (_user == null) return;

    try {
      final updates = <String, dynamic>{};
      bool needsUpdate = false;

      // Check if name is missing or empty
      if (userData['name'] == null || userData['name'].toString().isEmpty) {
        updates['name'] = _user!.displayName ?? 'User';
        needsUpdate = true;
      }

      // Check if email is missing
      if (userData['email'] == null || userData['email'].toString().isEmpty) {
        updates['email'] = _user!.email;
        needsUpdate = true;
      }

      // Check if role is missing
      if (userData['role'] == null || userData['role'].toString().isEmpty) {
        updates['role'] = _selectedRole ?? 'recipient';
        needsUpdate = true;
      }

      if (needsUpdate) {
        updates['updatedAt'] = FieldValue.serverTimestamp();
        await _firestore.collection('users').doc(_user!.uid).update(updates);
      }
    } catch (e) {
      AppLogger.error('Failed to update user profile in Firestore', e);
    }
  }

  // ===== PASSWORD RESET METHOD =====
  // Handles password recovery for users who have forgotten their password

  /// Send a password reset email to the specified email address
  /// This method uses Firebase Auth's built-in password reset functionality
  /// Users receive an email with a link to reset their password
  Future<void> resetPassword(String email) async {
    _setLoading(true);
    _error = null;
    try {
      await _auth.sendPasswordResetEmail(email: email);
      AppLogger.info('Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      _error = _getPasswordResetErrorMessage(e.code);
      AppLogger.error('Password reset failed: ${e.code} - ${e.message}');
      throw Exception(_error);
    } catch (e) {
      _error = 'An unexpected error occurred. Please try again.';
      AppLogger.error('Unexpected password reset error', e);
      throw Exception(_error);
    } finally {
      _setLoading(false);
    }
  }

  String _getPasswordResetErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'invalid-credential':
        return 'Invalid email address. Please check and try again.';
      default:
        return 'Failed to send password reset email. Please try again.';
    }
  }

  // ===== USER SIGN OUT METHOD =====
  // Handles user logout and session cleanup

  /// Sign out the current user and clear all session data
  /// This method performs the following cleanup:
  /// - Firebase Auth sign out
  /// - Local user state clearing
  /// - Role preference removal
  /// - UI notification for state changes
  Future<void> signOut() async {
    try {
      // Clear local state first
      _user = null;
      _selectedRole = null;
      _isLoading = false;
      _error = null;

      // Clear all stored preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_role');
      await prefs.remove('user_id');
      await prefs.remove('user_email');
      await prefs.remove('user_name');

      // Sign out from Firebase
      await _auth.signOut();

      notifyListeners();
    } catch (e) {
      // Even if there's an error, clear local state
      _user = null;
      _selectedRole = null;
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // ===== UTILITY METHODS =====
  // Helper methods for internal state management

  /// Set the loading state and notify UI listeners
  /// This method is used internally to manage loading states
  /// and ensure UI updates when async operations start/complete
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // Trigger UI rebuild
  }

  // ===== CONNECTIVITY CHECK METHOD =====
  // Placeholder for future Firestore connectivity validation

  /// Check Firestore connectivity and connection status
  /// This method is a placeholder for future implementation
  /// to validate database connectivity before operations
  Future checkFirestoreConnectivity() async {
    // TODO: Implement Firestore connectivity check
    // This could include ping tests, connection validation, etc.
  }
}
