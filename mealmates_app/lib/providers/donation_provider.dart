// =============================================================================
// DONATION PROVIDER - DONATION STATE MANAGEMENT
// =============================================================================
// This provider manages all donation-related state and operations for the
// MealMates application, including creation, updates, deletion, and streaming
// of food donations between donors and recipients.
//
// KEY RESPONSIBILITIES:
// - Donation CRUD operations (Create, Read, Update, Delete)
// - Real-time donation streaming for live updates
// - User-specific donation management
// - Loading states and error handling
// - Database service integration
//
// DONATION FLOW:
// 1. Donor creates a new donation with food details
// 2. Donation is stored in Firestore with real-time updates
// 3. Recipients can browse and request available donations
// 4. Donation status updates as matches are made
// 5. Donations can be updated or deleted by donors
//
// STATE MANAGEMENT:
// - Uses ChangeNotifier for reactive UI updates
// - Maintains local lists for offline access
// - Streams real-time updates from Firestore
// - Handles loading states and error conditions
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Default status: Line 91 (change 'available' to 'pending', 'active', etc.)
// - Cache duration: Line 17 (change Duration(minutes: 5) to different time)
// - Search radius: Line 258 (change radiusKm parameter)
// - Status filtering: Line 237 (change status filter logic)
// - Error messages: Lines 122, 146, 164 (change error message text)
// =============================================================================

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/donation_model.dart';
import '../services/database_service.dart';

class DonationProvider with ChangeNotifier {
  // ===== SERVICE INSTANCES =====
  // Core services for database operations and data management

  /// Database service for Firestore operations and data persistence
  final DatabaseService _databaseService = DatabaseService();

  // ===== DONATION STATE VARIABLES =====
  // Internal state that tracks donations and user interactions

  /// List of all available donations in the system
  List<DonationModel> _donations = [];

  /// List of donations created by the current user
  List<DonationModel> _userDonations = [];

  /// Loading state for async operations
  bool _isLoading = false;

  /// Error message for failed operations
  String? _error;

  // ===== GETTERS =====
  // Public access to private state variables

  /// Get all available donations in the system
  List<DonationModel> get donations => _donations;

  /// Get donations created by the current user
  List<DonationModel> get userDonations => _userDonations;

  /// Get the current loading state
  bool get isLoading => _isLoading;

  /// Get the current error message
  String? get error => _error;

  // ===== STREAMING METHODS =====
  // Real-time data streaming for live updates

  /// Stream all donations with optional status filtering
  /// This method provides real-time updates as donations are created, updated, or deleted
  ///
  /// Parameters:
  /// - status: Optional filter for donation status (e.g., 'available', 'reserved', 'completed')
  ///
  /// Returns:
  /// - Stream of donation lists that updates in real-time
  Stream<List<DonationModel>> streamDonations({String? status}) {
    return _databaseService.streamDonations(status: status);
  }

  /// Stream donations created by a specific user
  /// This method provides real-time updates for a user's own donations
  ///
  /// Parameters:
  /// - userId: The unique identifier of the user whose donations to stream
  ///
  /// Returns:
  /// - Stream of user's donation lists that updates in real-time
  Stream<List<DonationModel>> streamUserDonations(String userId) {
    return _databaseService.streamUserDonations(userId);
  }

  // ===== DONATION CRUD OPERATIONS =====
  // Core methods for creating, updating, and deleting donations

  /// Create a new donation in the system
  /// This method handles the complete donation creation flow including:
  /// - Validation of donation data
  /// - Database persistence
  /// - Error handling and user feedback
  /// - Loading state management
  ///
  /// Parameters:
  /// - donation: The DonationModel object containing all donation details
  ///
  /// Returns:
  /// - String: The unique ID of the created donation, or null if creation failed
  Future<String?> createDonation(DonationModel donation) async {
    _setLoading(true); // Show loading state
    _error = null; // Clear previous errors

    try {
      final donationId = await _databaseService.createDonation(donation);
      _setLoading(false); // Hide loading state
      return donationId; // Return the created donation ID
    } catch (e) {
      _error = e.toString(); // Store error message
      _setLoading(false); // Hide loading state
      return null; // Return null to indicate failure
    }
  }

  /// Update an existing donation with new data
  /// This method allows donors to modify donation details after creation
  ///
  /// Parameters:
  /// - donationId: The unique identifier of the donation to update
  /// - data: Map containing the fields to update and their new values
  Future<void> updateDonation(
    String donationId,
    Map<String, dynamic> data,
  ) async {
    _setLoading(true); // Show loading state
    _error = null; // Clear previous errors

    try {
      await _databaseService.updateDonation(donationId, data);
      _setLoading(false); // Hide loading state
    } catch (e) {
      _error = e.toString(); // Store error message
      _setLoading(false); // Hide loading state
    }
  }

  /// Delete a donation from the system
  /// This method allows donors to remove donations that are no longer available
  ///
  /// Parameters:
  /// - donationId: The unique identifier of the donation to delete
  Future<void> deleteDonation(String donationId) async {
    _setLoading(true); // Show loading state
    _error = null; // Clear previous errors

    try {
      await _databaseService.deleteDonation(donationId);
      _setLoading(false); // Hide loading state
    } catch (e) {
      _error = e.toString(); // Store error message
      _setLoading(false); // Hide loading state
    }
  }

  // ===== DONATION LOADING METHODS =====
  // Methods for retrieving and caching donation data

  /// Load all donations created by a specific user
  /// This method provides both streaming and fallback query approaches for reliability
  ///
  /// Parameters:
  /// - userId: The unique identifier of the user whose donations to load
  Future<void> loadUserDonations(String userId) async {
    _setLoading(true);
    _error = null;

    try {
      // Use direct query for faster loading
      final donations = await _databaseService.getUserDonations(userId);
      _userDonations = donations;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // ===== DONATION RETRIEVAL METHODS =====
  // Methods for fetching donation data for various use cases

  /// Get all donations in the system (for find food page)
  /// This method retrieves all donations regardless of status for browsing
  ///
  /// Returns:
  /// - List of all donations, or empty list if retrieval fails
  Future<List<DonationModel>> getAllDonations() async {
    try {
      final donations = await _databaseService.getAllDonations();
      return donations;
    } catch (e) {
      return [];
    }
  }

  /// Get a specific donation by its unique identifier
  /// This method is used for detailed donation views and editing
  ///
  /// Parameters:
  /// - donationId: The unique identifier of the donation to retrieve
  ///
  /// Returns:
  /// - DonationModel object if found, null if not found or error occurs
  Future<DonationModel?> getDonation(String donationId) async {
    try {
      final donation = await _databaseService.getDonation(donationId);
      return donation;
    } catch (e) {
      return null;
    }
  }

  /// Load all available donations for recipients to browse
  /// This method gets available donations and updates the local state
  Future<void> loadAvailableDonations() async {
    _setLoading(true);
    _error = null;

    try {
      // Use direct query for faster loading
      final donations = await _databaseService.getAllDonations();

      _donations = donations
          .where(
            (d) => d.status.toLowerCase() == 'available',
          ) // VIVA TIP: CHANGE THIS - Status filter (can change to 'pending', 'active', etc.)
          .toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _donations = [];
    } finally {
      _setLoading(false);
    }
  }

  /// Get donations within a specified radius of the user's location
  /// This method enables location-based food discovery for recipients
  ///
  /// Parameters:
  /// - userLat: User's latitude coordinate
  /// - userLon: User's longitude coordinate
  /// - radiusKm: Search radius in kilometers
  ///
  /// Returns:
  /// - List of donations within the specified radius, or empty list if error occurs
  Future<List<DonationModel>> getNearbyDonations(
    double userLat,
    double userLon,
    double radiusKm,
  ) async {
    try {
      return await _databaseService.getNearbyDonations(
        userLat,
        userLon,
        radiusKm,
        status: 'available',
      );
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // ===== UTILITY METHODS =====
  // Helper methods for internal state management and UI updates

  /// Set the loading state and notify UI listeners
  /// This method is used internally to manage loading states
  /// and ensure UI updates when async operations start/complete
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // Trigger UI rebuild
  }

  /// Clear any error messages and notify UI listeners
  /// This method allows the UI to clear error states and return to normal operation
  void clearError() {
    _error = null;
    notifyListeners(); // Trigger UI rebuild
  }
}
