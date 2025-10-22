import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/advertisement_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/donation_provider.dart';
import '../../models/notification_model.dart';
import '../../models/donation_model.dart';
import '../../config/routes.dart';
import '../../config/colors.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/advertisement_banner.dart';
import '../../widgets/impact_squares.dart';
import '../../widgets/responsive_wrapper.dart';
import '../../widgets/loading_widget.dart';
import '../../l10n/app_localizations.dart';
import '../../services/location_service.dart';
import '../../services/database_service.dart';
import '../../services/district_service.dart';
import '../donation/find_food_screen.dart';
import '../../config/enhanced_theme.dart';
import '../../widgets/enhanced_components.dart';
import '../../widgets/responsive_image_widget.dart';

class RecipientDashboard extends StatefulWidget {
  const RecipientDashboard({super.key});

  @override
  State<RecipientDashboard> createState() => _RecipientDashboardState();
}

class _RecipientDashboardState extends State<RecipientDashboard> {
  int _currentIndex = 0;
  Map<String, dynamic> _userStats = {};
  bool _isLoadingStats = true;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();

    // Defer loading until after the build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadData();
      await _ensureUserLocation();
    });
  }

  Future<void> _ensureUserLocation() async {
    try {
      if (!mounted) return;
      final userProvider = context.read<UserProvider>();
      final user = userProvider.user;

      // Check if user has location coordinates
      if (user != null && (user.latitude == null || user.longitude == null)) {
        final locationData = await LocationService.getLocationWithAddress();
        if (locationData != null && mounted) {
          // Update user location in database
          await DatabaseService().updateUserLocation(
            user.id,
            locationData['latitude'],
            locationData['longitude'],
            locationData['address'],
          );

          // Refresh user data
          if (mounted) {
            await userProvider.loadUser(user.id);
          }
        }
      }
    } catch (e) {
      // Don't show error to user, location is optional
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();

    if (auth.user != null) {
      // Ensure user data is loaded first
      if (!mounted) return;
      final userProvider = context.read<UserProvider>();
      if (userProvider.user == null) {
        await userProvider.loadUser(auth.user!.uid);
      }

      // Load all data in parallel for better performance
      if (!mounted) return;
      try {
        // Add timeout to prevent infinite loading
        await Future.any([
          Future.wait([
            // Load each provider individually to identify which one fails
            _loadWithTimeout(() async {
              await context.read<DonationProvider>().loadAvailableDonations();
            }, 'donations'),

            _loadWithTimeout(() async {
              await context.read<AdvertisementProvider>().loadAdvertisements();
            }, 'advertisements'),

            _loadWithTimeout(() async {
              await context.read<NotificationProvider>().loadNotifications(
                auth.user!.uid,
              );
            }, 'notifications'),

            _loadWithTimeout(() async {
              await _loadUserStats(auth.user!.uid);
            }, 'user stats'),
          ]),
          Future.delayed(const Duration(seconds: 10)), // 10 second timeout
        ]);
      } catch (e) {
        // Continue anyway, don't block the UI
      } finally {
        if (mounted) {
          setState(() {
            _isLoadingData = false;
          });
        }
      }
    }
  }

  Future<void> _loadUserStats(String userId) async {
    try {
      if (!mounted) return;
      setState(() {
        _isLoadingStats = true;
      });

      final databaseService = DatabaseService();
      final stats = await databaseService.getUserStats(userId, 'recipient');

      if (mounted) {
        setState(() {
          _userStats = stats;
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  /// Helper method to load data with timeout
  Future<void> _loadWithTimeout(
    Future<void> Function() loadFunction,
    String name,
  ) async {
    try {
      await loadFunction().timeout(const Duration(seconds: 5));
    } catch (e) {
      // Continue anyway
    }
  }

  String _getLocationDisplayText(DonationModel donation) {
    // Priority order: district -> pickup location -> coordinates
    if (donation.district != null && donation.district!.isNotEmpty) {
      return donation.district!;
    }

    if (donation.pickupLocation.isNotEmpty) {
      // Extract district from pickup location if possible
      final location = donation.pickupLocation;
      if (location.contains(',')) {
        final parts = location.split(',');
        if (parts.length >= 2) {
          // Try to get district from location string
          final districtPart = parts[parts.length - 2].trim();
          if (districtPart.toLowerCase().contains('district')) {
            return districtPart;
          }
          // If no district found, return the main area
          return parts[0].trim();
        }
      }
      return location;
    }

    if (donation.latitude != null && donation.longitude != null) {
      return 'Location Available';
    }

    return 'Location Not Set';
  }

  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        // Reset to home index
        setState(() {
          _currentIndex = 0;
        });
        break;
      case 1:
        // Temporarily update index for visual feedback
        setState(() {
          _currentIndex = 1;
        });
        Navigator.pushNamed(context, AppRoutes.myRequests).then((_) {
          // Reset to home when returning
          if (mounted) {
            setState(() {
              _currentIndex = 0;
            });
          }
        });
        break;
      case 2:

        // Navigation feedback is handled by the debug logs

        // Temporarily update index for visual feedback
        setState(() {
          _currentIndex = 2;
        });

        _navigateToFindFood();
        break;
      case 3:
        // Temporarily update index for visual feedback
        setState(() {
          _currentIndex = 3;
        });
        Navigator.pushNamed(context, AppRoutes.profile).then((_) {
          // Reset to home when returning
          if (mounted) {
            setState(() {
              _currentIndex = 0;
            });
          }
        });
        break;
    }
  }

  Future<void> _navigateToFindFood() async {
    try {
      // First try named route navigation
      try {
        await Navigator.pushNamed(context, AppRoutes.findFood);

        // Reset to home when returning
        if (mounted) {
          setState(() {
            _currentIndex = 0;
          });
        }
        return;
      } catch (namedRouteError) {
        // Fallback: Use direct MaterialPageRoute
        if (mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FindFoodScreen()),
          );
        }

        // Reset to home when returning
        if (mounted) {
          setState(() {
            _currentIndex = 0;
          });
        }
      }
    } catch (error) {
      // Reset index on error
      if (mounted) {
        setState(() {
          _currentIndex = 0;
        });

        // Show error message to user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Navigation to Find Food failed'),
                Text(
                  'Error: ${error.toString()}',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Show loading state while auth is initializing or user is null
    if (auth.isLoading || auth.user == null) {
      return Scaffold(
        body: LoadingWidget(
          message: auth.isLoading
              ? 'Initializing MealMates...'
              : 'Loading your dashboard...',
          subtitle: 'Please wait while we set up your dashboard',
        ),
      );
    }

    // Check if user has recipient role
    if (auth.selectedRole != 'recipient') {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Access Denied'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Access Denied',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This dashboard is only for recipients.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.roleSelection,
                  );
                },
                child: const Text('Select Role'),
              ),
            ],
          ),
        ),
      );
    }
    final advertisementProvider = context.watch<AdvertisementProvider>();
    final notificationProvider = context.watch<NotificationProvider>();
    final donationProvider = context.watch<DonationProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;
    final l10n = AppLocalizations.of(context)!;

    // Show loading if user data is not loaded yet
    if (userProvider.isLoading || user == null || _isLoadingData) {
      return Scaffold(
        body: LoadingWidget(
          message: 'Loading user data...',
          subtitle: 'Please wait while we load your profile',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user.name}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              'Welcome back!',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.8),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                spreadRadius: 0,
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              return Container(
                margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications, size: 20),
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.notificationList,
                        );
                      },
                      color: Colors.white,
                    ),
                    if (notificationProvider.unreadCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.error, AppColors.errorLight],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.error.withOpacity(0.3),
                                spreadRadius: 0,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            notificationProvider.unreadCount > 99
                                ? '99+'
                                : notificationProvider.unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundImage: user.profileImageUrl != null
                  ? NetworkImage(user.profileImageUrl!)
                  : null,
              child: user.profileImageUrl == null
                  ? const Icon(Icons.person, color: Colors.white, size: 20)
                  : null,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _buildHomePageContent(
          advertisementProvider,
          notificationProvider,
          donationProvider,
          user,
          l10n,
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: 'recipient',
      ),
    );
  }

  Widget _buildHomePageContent(
    AdvertisementProvider advertisementProvider,
    NotificationProvider notificationProvider,
    DonationProvider donationProvider,
    dynamic user,
    AppLocalizations l10n,
  ) {
    return ResponsiveWrapper(
      mobile: _buildMobileLayout(
        advertisementProvider,
        notificationProvider,
        donationProvider,
        user,
        l10n,
      ),
      tablet: _buildTabletLayout(
        advertisementProvider,
        notificationProvider,
        donationProvider,
        user,
        l10n,
      ),
      desktop: _buildDesktopLayout(
        advertisementProvider,
        notificationProvider,
        donationProvider,
        user,
        l10n,
      ),
    );
  }

  Widget _buildMobileLayout(
    AdvertisementProvider advertisementProvider,
    NotificationProvider notificationProvider,
    DonationProvider donationProvider,
    dynamic user,
    AppLocalizations l10n,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        100,
      ), // Extra bottom padding to avoid navigation bar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Advertisement Banner
          AdvertisementBanner(
            advertisements: advertisementProvider.advertisements
                .take(5)
                .toList(),
            height: 220,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
          ),

          const SizedBox(height: 24),

          // Quick Stats
          _buildQuickStats(donationProvider, notificationProvider),

          const SizedBox(height: 24),

          // Suggested for You
          _buildSuggestedForYou(donationProvider, user),

          const SizedBox(height: 24),

          // Personal Impact
          _buildPersonalImpact(notificationProvider, user),

          const SizedBox(height: 24),

          // Recent Activity
          EnhancedSectionHeader(
            title: 'Recent Activity',
            subtitle: 'Your latest updates',
            icon: Icons.history,
          ),
          const SizedBox(height: 16),

          _buildRecentActivities(notificationProvider, l10n),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(
    AdvertisementProvider advertisementProvider,
    NotificationProvider notificationProvider,
    DonationProvider donationProvider,
    dynamic user,
    AppLocalizations l10n,
  ) {
    return ResponsiveContainer(
      maxWidth: 800,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Advertisement Banner
            AdvertisementBanner(
              advertisements: advertisementProvider.advertisements
                  .take(5)
                  .toList(),
              height: 220,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 4),
            ),

            const SizedBox(height: 32),

            // Quick Stats and Suggested for You in Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: _buildQuickStats(
                    donationProvider,
                    notificationProvider,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: _buildSuggestedForYou(donationProvider, user),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Personal Impact and Recent Activity in Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: _buildPersonalImpact(notificationProvider, user),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EnhancedSectionHeader(
                        title: 'Recent Activity',
                        subtitle: 'Your latest updates',
                        icon: Icons.history,
                      ),
                      const SizedBox(height: 16),
                      _buildRecentActivities(notificationProvider, l10n),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(
    AdvertisementProvider advertisementProvider,
    NotificationProvider notificationProvider,
    DonationProvider donationProvider,
    dynamic user,
    AppLocalizations l10n,
  ) {
    return ResponsiveContainer(
      maxWidth: 1200,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Advertisement Banner and Quick Stats
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: AdvertisementBanner(
                    advertisements: advertisementProvider.advertisements
                        .take(5)
                        .toList(),
                    height: 220,
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 4),
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  flex: 1,
                  child: _buildQuickStats(
                    donationProvider,
                    notificationProvider,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // Middle Row: Suggested for You and Personal Impact
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildSuggestedForYou(donationProvider, user),
                ),
                const SizedBox(width: 32),
                Expanded(
                  flex: 1,
                  child: _buildPersonalImpact(notificationProvider, user),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // Bottom Row: Recent Activity
            EnhancedSectionHeader(
              title: 'Recent Activity',
              subtitle: 'Your latest updates',
              icon: Icons.history,
            ),
            const SizedBox(height: 24),
            _buildRecentActivities(notificationProvider, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(
    DonationProvider donationProvider,
    NotificationProvider notificationProvider,
  ) {
    if (donationProvider.isLoading || notificationProvider.isLoading) {
      return EnhancedCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EnhancedSectionHeader(
              title: 'Quick Overview',
              subtitle: 'Your current status',
              icon: Icons.dashboard,
            ),
            const SizedBox(height: EnhancedTheme.spacingM),
            const Center(child: CircularProgressIndicator()),
          ],
        ),
      );
    }

    final availableDonations = donationProvider.donations
        .where(
          (d) =>
              d.status.toLowerCase() == 'available' &&
              d.expiryDate.isAfter(DateTime.now()),
        )
        .length;

    final activeRequests = notificationProvider.notifications
        .where((n) => n.type == 'donation_request' && !n.isRead)
        .length;

    final metrics = [
      ImpactMetric(
        value: availableDonations.toString(),
        label: 'Available Food',
        icon: Icons.restaurant,
        color: EnhancedTheme.primaryGreen,
      ),
      ImpactMetric(
        value: activeRequests.toString(),
        label: 'Active Requests',
        icon: Icons.pending_actions,
        color: EnhancedTheme.warningColor,
      ),
      ImpactMetric(
        value: notificationProvider.unreadCount.toString(),
        label: 'Notifications',
        icon: Icons.notifications,
        color: EnhancedTheme.infoColor,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive layout based on screen width
        final isWideScreen = constraints.maxWidth > 600;
        final maxItemsPerRow = isWideScreen ? 3 : 2;

        return EnhancedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              EnhancedSectionHeader(
                title: 'Quick Overview',
                subtitle: 'Your current status',
                icon: Icons.dashboard,
              ),
              const SizedBox(height: EnhancedTheme.spacingM),
              // Remove Flexible and use mainAxisSize.min instead
              ImpactSquares(
                metrics: metrics,
                style: ImpactSquareStyle.modern,
                maxItemsPerRow: maxItemsPerRow,
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSuggestedForYou(DonationProvider donationProvider, user) {
    if (donationProvider.isLoading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suggested for You',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    final availableDonations = donationProvider.donations
        .where(
          (d) =>
              d.status.toLowerCase() == 'available' &&
              d.expiryDate.isAfter(DateTime.now()),
        )
        .toList();

    // Get user preferences for suggestions
    final userPreferences = user?.preferences ?? [];

    // Filter by district - only show donations from the same district as the user
    List<DonationModel> districtFilteredDonations = availableDonations;

    if (user?.district != null && user!.district!.isNotEmpty) {
      districtFilteredDonations = availableDonations.where((donation) {
        // Get donation district from donation model or extract from pickup location
        final donationDistrict = DistrictService.getDonationDistrict(
          donation.district,
          donation.pickupLocation,
        );

        // Check if districts match
        return DistrictService.districtsMatch(user.district, donationDistrict);
      }).toList();
    }

    // If no district matches found, show all available donations
    if (districtFilteredDonations.isEmpty && availableDonations.isNotEmpty) {
      districtFilteredDonations = availableDonations;
    }

    // Then filter by user preferences from district-filtered donations
    List<DonationModel> suggestedDonations = districtFilteredDonations
        .where((donation) {
          // If user has preferences, prioritize matching categories
          if (userPreferences.isNotEmpty) {
            return userPreferences.any(
              (pref) =>
                  donation.category?.toLowerCase().contains(
                        pref.toLowerCase(),
                      ) ==
                      true ||
                  donation.foodName.toLowerCase().contains(pref.toLowerCase()),
            );
          }
          // If no preferences, show recent donations
          return true;
        })
        .take(3)
        .toList();

    // If no preference matches, show most recent district-filtered donations
    if (suggestedDonations.isEmpty) {
      suggestedDonations = districtFilteredDonations.take(3).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Suggested for You',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.findFood);
              },
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (suggestedDonations.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.restaurant_menu, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 12),
                Text(
                  'No suggestions available',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Check back later for personalized recommendations',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...suggestedDonations.map(
            (donation) => _buildSuggestedFoodCard(donation),
          ),
      ],
    );
  }

  Widget _buildSuggestedFoodCard(DonationModel donation) {
    final timeRemaining = donation.expiryDate.difference(DateTime.now());
    final hoursRemaining = timeRemaining.inHours;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.donationDetails,
          arguments: {'donationId': donation.id},
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ResponsiveImageWidget(
              imageUrl: donation.imageUrl,
              width: 60,
              height: 60,
              borderRadius: BorderRadius.circular(12),
              placeholder: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF2196F3).withOpacity(0.1),
                      const Color(0xFF2196F3).withOpacity(0.2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.restaurant_menu,
                  color: const Color(0xFF2196F3),
                  size: 24,
                ),
              ),
              errorWidget: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF2196F3).withOpacity(0.1),
                      const Color(0xFF2196F3).withOpacity(0.2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.restaurant_menu,
                  color: const Color(0xFF2196F3),
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    donation.foodName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${donation.quantity} ${donation.quantityType}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF757575),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 14,
                        color: const Color(0xFF757575),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _getLocationDisplayText(donation),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF757575),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: hoursRemaining < 6 ? Colors.red : Colors.orange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hoursRemaining < 24
                            ? '${hoursRemaining}h left'
                            : '${timeRemaining.inDays}d left',
                        style: TextStyle(
                          fontSize: 12,
                          color: hoursRemaining < 6
                              ? Colors.red
                              : Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Color(0xFF2196F3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to calculate distance between two points

  Widget _buildPersonalImpact(NotificationProvider notificationProvider, user) {
    if (_isLoadingStats) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Progress',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    // Get real impact statistics from database
    final mealsReceived = _userStats['estimatedMealsReceived'] ?? 0;
    final totalReceived = _userStats['totalReceived'] ?? 0;
    final moneySaved = _userStats['estimatedSavings'] ?? 0.0;
    final uniqueDonors = _userStats['uniqueDonors'] ?? 0;

    // If no real data available, show a message instead of hardcoded values
    if (mealsReceived == 0 && totalReceived == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Progress',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.withValues(alpha: 0.1),
                  Colors.blue.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.green.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.rocket_launch, size: 48, color: Colors.green),
                const SizedBox(height: 12),
                Text(
                  'Start Your Impact Journey',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Request your first meal and start making a difference in your community!',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.findFood);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Find Food'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final metrics = [
      ImpactMetric(
        value: mealsReceived.toString(),
        label: 'Meals Received',
        icon: Icons.restaurant_menu,
        color: const Color(0xFF4CAF50),
      ),
      ImpactMetric(
        value: uniqueDonors.toString(),
        label: 'Donors Connected',
        icon: Icons.people,
        color: const Color(0xFF2196F3),
      ),
      ImpactMetric(
        value: 'Rs.${moneySaved.toStringAsFixed(0)}',
        label: 'Money Saved',
        color: const Color(0xFFFF9800),
        icon: Icons.savings,
      ),
      ImpactMetric(
        value: totalReceived.toString(),
        label: 'Total Requests',
        icon: Icons.inventory,
        color: const Color(0xFF9C27B0),
      ),
    ];

    return ImpactSquares(
      metrics: metrics,
      style: ImpactSquareStyle.glassmorphism,
      maxItemsPerRow: 2,
      title: 'Your Impact',
      titleStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildRecentActivities(
    NotificationProvider notificationProvider,
    AppLocalizations l10n,
  ) {
    if (notificationProvider.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (notificationProvider.error != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Error loading activities: ${notificationProvider.error}',
                style: TextStyle(color: Colors.red[700], fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    final recentNotifications = notificationProvider.notifications
        .take(3)
        .toList();

    if (recentNotifications.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.notifications_none, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'No recent activity',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your recent activities will appear here',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: recentNotifications.asMap().entries.map((entry) {
        final index = entry.key;
        final notification = entry.value;

        return Padding(
          padding: EdgeInsets.only(
            bottom: index < recentNotifications.length - 1 ? 12 : 0,
          ),
          child: _buildActivityCard(
            title: notification.title,
            subtitle: notification.body,
            icon: notification.icon,
            color: notification.color,
            timeAgo: notification.formattedTime,
            isRead: notification.isRead,
            onTap: () {
              // Mark as read if not already read
              if (!notification.isRead) {
                notificationProvider.markAsRead(notification.id);
              }
              // Handle notification tap based on type
              _handleNotificationTap(notification);
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActivityCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? timeAgo,
    bool isRead = true,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: isRead
              ? null
              : Border.all(color: Colors.blue.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isRead
                                ? FontWeight.w500
                                : FontWeight.bold,
                          ),
                        ),
                      ),
                      if (timeAgo != null)
                        Text(
                          timeAgo,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _handleNotificationTap(NotificationModel notification) {
    // Handle different notification types
    switch (notification.type) {
      case 'donation_request':
      case 'match_status':
        Navigator.pushNamed(context, AppRoutes.matches);
        break;
      case 'chat_message':
        Navigator.pushNamed(context, AppRoutes.chat);
        break;
      case 'new_donation_nearby':
        Navigator.pushNamed(context, AppRoutes.findFood);
        break;
      default:
        // Default action - could navigate to notifications screen
        break;
    }
  }
}
