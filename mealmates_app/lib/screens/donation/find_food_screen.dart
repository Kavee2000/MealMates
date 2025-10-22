// =============================================================================
// FIND FOOD SCREEN - DONATION DISCOVERY FOR RECIPIENTS
// =============================================================================
// This screen allows recipients to browse and search for available food donations.
// Features category filtering, search functionality, and map view.
//
// KEY FEATURES:
// - Search and filter donations by category
// - Map view for geographical browsing
// - List view for detailed browsing
// - District-based filtering
// - Real-time donation updates
// - Request donation functionality
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Default category: Line 24 (change 'All' to 'Cooked Meals', etc.)
// - Tab index: Line 29 (change 2 to different tab index)
// - Categories: Lines 31-34 (add/remove food categories)
// - Search delay: Line 43 (change Duration(milliseconds: 100))
// - Screen title: Line 50 (change 'Find Food' to 'Discover Food', etc.)
// - Add new filters: Add new filtering options
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/donation_model.dart';
import '../../config/colors.dart';
import '../../config/sri_lanka_constants.dart';
import '../../config/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../services/district_service.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/osm_donations_map_widget.dart';

class FindFoodScreen extends StatefulWidget {
  const FindFoodScreen({super.key});

  @override
  State<FindFoodScreen> createState() => _FindFoodScreenState();
}

class _FindFoodScreenState extends State<FindFoodScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory =
      'All'; // VIVA TIP: CHANGE THIS - Default category (can change to 'Cooked Meals', 'Fresh Food', etc.)
  // District-based matching instead of radius
  bool _isLoading =
      false; // VIVA TIP: CHANGE THIS - Loading state (can change to true for auto-loading)
  List<DonationModel> _donations = [];
  List<DonationModel> _filteredDonations = [];
  final int _currentIndex =
      2; // VIVA TIP: CHANGE THIS - Tab index (can change to 0, 1, 3, etc.)

  final List<String> _categories = [
    'All',
    ...SriLankaConstants.sriLankanFoodCategories,
  ];

  @override
  void initState() {
    super.initState();
    // Initialize Find Food Screen
    // Use a delayed approach to ensure the widget tree is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Add a small delay to ensure providers are ready
      Future.delayed(const Duration(milliseconds: 100), () {
        // VIVA TIP: CHANGE THIS - Search delay (can change to 50, 200, 500 milliseconds)
        if (mounted) {
          _loadDonations();
        }
      });
    });
  }

  Future<void> _openMapView() async {
    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OSMDonationsMapWidget(
            title: 'Available Donations',
            onDonationSelected: (donation) {
              Navigator.pushNamed(
                context,
                AppRoutes.donationDetails,
                arguments: {'donationId': donation.id},
              );
            },
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening map: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.recipientDashboard,
          (route) => false,
        );
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.myRequests);
        break;
      case 2:
        // Already on find food screen
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.profile);
        break;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if donations need to be loaded

    // Only reload if not already loading and donations are empty
    // Add additional check to prevent infinite loops
    if (!_isLoading && _donations.isEmpty && mounted) {
      // Load donations if conditions are met
      _loadDonations();
    } else {
      // Skip loading - already in progress or data exists
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _requestLocationAndReload() async {
    // District-based matching - redirect to profile settings
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please update your district in profile settings to see local donations',
          ),
          backgroundColor: Colors.blue,
        ),
      );

      // Navigate to profile settings
      Navigator.pushNamed(context, AppRoutes.editProfile);
    }
  }

  Future<void> _forceRefresh() async {
    // Force refresh triggered
    setState(() {
      _donations.clear();
      _filteredDonations.clear();
    });
    await _loadDonations();
  }

  Future<void> _loadDonations() async {
    if (_isLoading) {
      // Already loading, skip duplicate call
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Loading donations for find food screen

      final user = context.read<UserProvider>().user;
      final donationProvider = context.read<DonationProvider>();

      // Load available donations if not already loaded
      if (donationProvider.donations.isEmpty) {
        // Loading donations from database

        try {
          await donationProvider.loadAvailableDonations().timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              // Timeout loading donations
              throw TimeoutException('Loading donations timed out');
            },
          );

          // Wait a moment for the stream to populate
          await Future.delayed(const Duration(milliseconds: 500));

          // Check if we got any data
          if (donationProvider.donations.isEmpty &&
              donationProvider.error != null) {
            throw Exception(
              'Failed to load donations: ${donationProvider.error}',
            );
          }
        } catch (e) {
          // Error loading donations: $e
          // Continue with empty list rather than hanging
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Failed to load donations: ${e.toString().length > 50 ? '${e.toString().substring(0, 50)}...' : e.toString()}',
                ),
                backgroundColor: Colors.red,
                action: SnackBarAction(
                  label: 'Retry',
                  textColor: Colors.white,
                  onPressed: _loadDonations,
                ),
              ),
            );
          }
        }
      }

      // Get all available donations from the provider
      final allDonations = donationProvider.donations;
      // Retrieved ${allDonations.length} donations from provider

      // Process retrieved donations

      List<DonationModel> filteredDonations = [];

      if (user != null) {
        // Filter donations by district instead of distance
        final userDistrict = DistrictService.getUserDistrict(
          user.address,
          user.district,
        );

        if (userDistrict != null) {
          // User has district information, filter by same district
          for (final donation in allDonations) {
            // Skip expired donations
            if (donation.expiryDate.isBefore(DateTime.now())) {
              continue;
            }

            // Check if donation is in the same district
            if (DistrictService.isDonationInSameDistrict(
              user.address,
              user.district,
              donation.district,
              donation.pickupLocation,
            )) {
              filteredDonations.add(donation);
            }
          }

          // Sort donations by creation time (newer first)
          filteredDonations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        } else {
          // User has no district information, show empty list
          filteredDonations = [];

          // Encourage user to set location with district information
          if (mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Please set your location to find donations in your district',
                  ),
                  backgroundColor: Colors.orange,
                  action: SnackBarAction(
                    label: 'Set Location',
                    textColor: Colors.white,
                    onPressed: _requestLocationAndReload,
                  ),
                  duration: const Duration(seconds: 5),
                ),
              );
            });
          }
        }
      } else {
        // No user logged in, show empty list
        filteredDonations = [];
      }

      setState(() {
        _donations = filteredDonations;
        _filteredDonations = filteredDonations;
      });

      // Apply current search and category filters
      _filterDonations();

      // District-based filtering complete
      // No need for additional messages as they're handled in the UI
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Error loading donations';

        // Provide specific error messages for common Firebase issues
        if (e.toString().contains('index')) {
          errorMessage = 'Database setup incomplete. Please contact support.';
        } else if (e.toString().contains('permission') ||
            e.toString().contains('denied')) {
          errorMessage =
              'Database access denied. Please check your connection.';
        } else if (e.toString().contains('network') ||
            e.toString().contains('offline')) {
          errorMessage =
              'Network error. Please check your internet connection.';
        } else if (e.toString().contains('timeout')) {
          errorMessage = 'Request timed out. Please try again.';
        }

        // Use post-frame callback to avoid showing SnackBar during build
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(errorMessage, style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                        'Technical details: ${e.toString()}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
                action: SnackBarAction(
                  label: 'Retry',
                  textColor: Colors.white,
                  onPressed: _loadDonations,
                ),
              ),
            );
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _filterDonations() {
    final searchTerm = _searchController.text.toLowerCase();

    // Filter donations based on search term and selected category

    setState(() {
      _filteredDonations = _donations.where((donation) {
        // Search term matching
        final matchesSearch =
            searchTerm.isEmpty ||
            (donation.title?.toLowerCase().contains(searchTerm) ?? false) ||
            donation.description.toLowerCase().contains(searchTerm) ||
            donation.foodName.toLowerCase().contains(searchTerm) ||
            donation.donorName.toLowerCase().contains(searchTerm);

        // Category matching logic
        bool matchesCategory;
        if (_selectedCategory == 'All') {
          // Show all donations when "All" is selected
          matchesCategory = true;
        } else {
          // For specific categories, check exact match first
          if (donation.category != null && donation.category!.isNotEmpty) {
            matchesCategory = donation.category == _selectedCategory;
          } else {
            // For donations without a category, try matching by food name
            matchesCategory = donation.foodName.toLowerCase().contains(
              _selectedCategory.toLowerCase(),
            );
          }
        }

        final matches = matchesSearch && matchesCategory;

        // Category filtering applied

        return matches;
      }).toList();
    });

    // Applied filtering: ${_filteredDonations.length} donations found
  }

  @override
  Widget build(BuildContext context) {
    // Build Find Food Screen UI

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.findFood,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                spreadRadius: 0,
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, size: 20),
            onPressed: () => Navigator.pop(context),
            color: Colors.white,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.map, size: 20),
              onPressed: _openMapView,
              tooltip: 'View donations on map',
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _forceRefresh,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Location Status Banner
                  _buildLocationStatusBanner(),

                  // Search and Filter Section
                  _buildSearchAndFilterSection(),

                  // Results Section
                  Expanded(
                    child: _filteredDonations.isEmpty
                        ? _buildEmptyState()
                        : _buildDonationsList(),
                  ),

                  // Clean professional UI - no debug info
                ],
              ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: 'recipient', // This screen is only for recipients
      ),
    );
  }

  Widget _buildLocationStatusBanner() {
    final user = context.watch<UserProvider>().user;
    final hasLocation = user?.latitude != null && user?.longitude != null;

    if (hasLocation) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: AppColors.primary.withValues(alpha: 0.1),
        child: Row(
          children: [
            Icon(Icons.location_on, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Showing donations in ${DistrictService.getUserDistrict(user?.address, user?.district) ?? 'your district'}',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: Colors.orange.withValues(alpha: 0.1),
        child: Row(
          children: [
            Icon(Icons.location_off, color: Colors.orange, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Set your location to find nearby donations',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.orange[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.profile);
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: Text(
                'Set Location',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.orange[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildSearchAndFilterSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  spreadRadius: 0,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for food donations...',
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
                prefixIcon: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.search, color: AppColors.primary, size: 20),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.clear,
                            color: Colors.grey.shade600,
                            size: 16,
                          ),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _filterDonations();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              onChanged: (value) {
                setState(() {});
                _filterDonations();
              },
            ),
          ),

          // Category Filter - Responsive
          Container(
            height: 50,
            margin: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width < 400 ? 16 : 20,
            ),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                final screenWidth = MediaQuery.of(context).size.width;
                final isSmallScreen = screenWidth < 400;

                return Container(
                  margin: EdgeInsets.only(right: isSmallScreen ? 8 : 12),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(25),
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                        _filterDonations();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.primaryDark,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: isSelected ? null : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(25),
                          border: isSelected
                              ? null
                              : Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.3,
                                    ),
                                    spreadRadius: 0,
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.grey.shade700,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // District and Results Info
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.05),
                  AppColors.secondary.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.location_city,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Searching in:',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (() {
                          final user = context.watch<UserProvider>().user;
                          return user != null
                              ? DistrictService.getUserDistrict(
                                      user.address,
                                      user.district,
                                    ) ??
                                    'Not Set'
                              : 'Not Set';
                        })(),
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_filteredDonations.length} results',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredDonations.length,
      itemBuilder: (context, index) {
        final donation = _filteredDonations[index];
        return _buildDonationCard(donation);
      },
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
    // Get district information for display
    final donationDistrict = DistrictService.getDonationDistrict(
      donation.district,
      donation.pickupLocation,
    );

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    return Container(
      margin: EdgeInsets.fromLTRB(
        isSmallScreen ? 12 : 16,
        0,
        isSmallScreen ? 12 : 16,
        isSmallScreen ? 16 : 20,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isSmallScreen ? 20 : 24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey.shade50],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(isSmallScreen ? 20 : 24),
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.donationDetails,
              arguments: {'donationId': donation.id},
            );
          },
          child: Padding(
            padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row with Image and Basic Info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            spreadRadius: 0,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: donation.imageUrl != null
                            ? Image.network(
                                donation.imageUrl!,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.grey.shade100,
                                          Colors.grey.shade200,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 40,
                                      color: Colors.grey.shade400,
                                    ),
                                  );
                                },
                              )
                            : Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.grey.shade100,
                                      Colors.grey.shade200,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.restaurant,
                                  size: 40,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(width: 20),

                    // Title and Basic Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            donation.title ?? donation.foodName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 8),

                          // Donor info
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Donated by: ${donation.donorName.isEmpty ? 'Anonymous' : donation.donorName}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          // District
                          if (donationDistrict != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      donationDistrict,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Description
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                  ),
                  child: Text(
                    donation.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(height: 16),

                // Bottom row with expiry, quantity, and action button
                Row(
                  children: [
                    // Expiry time
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.orange.shade600,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Expires',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.orange.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    _formatDateTime(donation.expiryDate),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.orange.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Quantity
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            spreadRadius: 0,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${donation.quantity}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'portions',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // View Details button
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondary,
                            AppColors.secondaryDark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.secondary.withValues(alpha: 0.3),
                            spreadRadius: 0,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.donationDetails,
                              arguments: {'donationId': donation.id},
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.visibility,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'View',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final donationProvider = context.watch<DonationProvider>();
    final user = context.watch<UserProvider>().user;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    String title = 'No donations found in your district';
    String subtitle = 'No donations available in your district at the moment';
    IconData icon = Icons.location_searching;
    Color iconColor = Colors.grey.shade400;
    Color primaryColor = AppColors.primary;

    // Provide specific messages based on the situation
    if (_isLoading) {
      title = 'Loading donations...';
      subtitle = 'Please wait while we fetch available food donations';
      icon = Icons.hourglass_empty;
      iconColor = AppColors.primary;
    } else if (donationProvider.error != null) {
      title = 'Connection Error';
      subtitle = 'Unable to load donations. Check your internet connection.';
      icon = Icons.error_outline;
      iconColor = AppColors.error;
      primaryColor = AppColors.error;
    } else if (donationProvider.donations.isEmpty) {
      title = 'No donations available';
      subtitle = 'No food donations have been posted yet. Check back later!';
      icon = Icons.inbox_outlined;
      iconColor = AppColors.warning;
      primaryColor = AppColors.warning;
    } else if (user?.latitude == null || user?.longitude == null) {
      title = 'Location required for radius search';
      subtitle =
          'Please set your location to find donations within your preferred radius';
      icon = Icons.location_off;
      iconColor = AppColors.secondary;
      primaryColor = AppColors.secondary;
    } else if (_selectedCategory != 'All') {
      // Category-specific empty state
      title = 'No ${_selectedCategory.toLowerCase()} donations found';
      subtitle =
          'No donations in the "${_selectedCategory}" category are available in your district. Try selecting "All" to see all available donations.';
      icon = Icons.category_outlined;
      iconColor = AppColors.warning;
      primaryColor = AppColors.warning;
    }

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
              MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.top -
              kToolbarHeight -
              200, // Account for header, search, and bottom nav
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(isSmallScreen ? 20 : 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon with background
                Container(
                  width: isSmallScreen ? 80 : 120,
                  height: isSmallScreen ? 80 : 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        primaryColor.withValues(alpha: 0.1),
                        primaryColor.withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(
                      isSmallScreen ? 40 : 60,
                    ),
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.2),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: isSmallScreen ? 40 : 60,
                    color: iconColor,
                  ),
                ),

                SizedBox(height: isSmallScreen ? 20 : 32),

                // Title
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 18 : 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: isSmallScreen ? 8 : 12),

                // Subtitle
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: isSmallScreen ? 24 : 40),

                // Action buttons based on the situation
                if (donationProvider.error != null)
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.error, AppColors.errorLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.error.withValues(alpha: 0.3),
                          spreadRadius: 0,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _forceRefresh,
                      icon: const Icon(Icons.refresh, size: 20),
                      label: const Text(
                        'Retry',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 24 : 32,
                          vertical: isSmallScreen ? 12 : 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  )
                else if (user?.latitude == null || user?.longitude == null)
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.secondary, AppColors.secondaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withValues(alpha: 0.3),
                          spreadRadius: 0,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _requestLocationAndReload,
                      icon: const Icon(Icons.location_on, size: 20),
                      label: const Text(
                        'Enable Location',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 24 : 32,
                          vertical: isSmallScreen ? 12 : 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  )
                else if (_selectedCategory != 'All')
                  // Category-specific action button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              spreadRadius: 0,
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedCategory = 'All';
                            });
                            _filterDonations();
                          },
                          icon: const Icon(Icons.category, size: 20),
                          label: const Text(
                            'View All Categories',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.symmetric(
                              horizontal: isSmallScreen ? 24 : 32,
                              vertical: isSmallScreen ? 12 : 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.isNegative) {
      final absDifference = difference.abs();
      if (absDifference.inDays > 0) {
        return 'Expired ${absDifference.inDays} days ago';
      } else if (absDifference.inHours > 0) {
        return 'Expired ${absDifference.inHours} hours ago';
      } else {
        return 'Expired ${absDifference.inMinutes} minutes ago';
      }
    } else {
      if (difference.inDays > 0) {
        return '${difference.inDays} days';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hours';
      } else {
        return '${difference.inMinutes} minutes';
      }
    }
  }
}
