// ============================================================================
// DONOR DASHBOARD - MAIN SCREEN FOR FOOD DONORS
// ============================================================================
// This is the main dashboard screen for users with 'donor' role.
// It displays their donations, matches, advertisements, and provides
// quick access to all donor-specific features.
//
// KEY FEATURES:
// - Advertisement banner carousel
// - Recent donations overview
// - Quick action buttons
// - Bottom navigation
// - Real-time data updates
// - Responsive design for all screen sizes
//
// DATA LOADING:
// - User profile data
// - User's donations
// - Active advertisements
// - Donation matches/requests
// - Notifications
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Screen title: Line 50 (change 'Donor Dashboard' to 'My Dashboard', etc.)
// - Button text: Lines 60, 70, 80 (change 'Create Donation' to 'Post Food', etc.)
// - Card titles: Lines 90, 100 (change 'Recent Donations' to 'My Posts', etc.)
// - Add/remove widgets: Add new cards or buttons
// - Change colors: Modify theme colors
// - Change layout: Reorder widgets
// ============================================================================

import 'package:flutter/material.dart';
import 'package:mealmates_app/widgets/advertisement_banner.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/donation_provider.dart';
import '../../providers/advertisement_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/matching_provider.dart';
import '../../models/donation_model.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/responsive_wrapper.dart';
import '../../widgets/impact_squares.dart';
import '../../widgets/loading_widget.dart';
import '../../config/enhanced_theme.dart';
import '../../widgets/enhanced_components.dart';
import '../../widgets/responsive_image_widget.dart';
import '../../config/routes.dart';
import '../../services/database_service.dart';

/// Main dashboard screen for donors
///
/// This screen provides donors with an overview of their activities,
/// donations, matches, and quick access to all donor features.
class DonorDashboard extends StatefulWidget {
  const DonorDashboard({super.key});

  @override
  State<DonorDashboard> createState() => _DonorDashboardState();
}

class _DonorDashboardState extends State<DonorDashboard> {
  // Current selected tab index for bottom navigation
  final int _currentIndex = 0;
  Map<String, dynamic> _userStats = {};
  bool _isLoadingStats = true;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    // Defer loading until after the build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadData();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh notifications when navigating to donor dashboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        context.read<NotificationProvider>().refreshNotifications(
          auth.user!.uid,
        );
      }
    });
  }

  /// Load all required data for the dashboard
  ///
  /// This method loads user data, donations, advertisements, matches,
  /// and notifications to populate the dashboard with current information.
  Future<void> _loadData() async {
    try {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        // Load critical data first for faster UI rendering
        await context.read<UserProvider>().loadUser(auth.user!.uid);

        if (mounted) {
          // Load all data in parallel for better performance
          await Future.wait([
            context.read<DonationProvider>().loadUserDonations(auth.user!.uid),
            context.read<AdvertisementProvider>().loadAdvertisements(),
            context.read<MatchingProvider>().loadDonorMatches(auth.user!.uid),
            context.read<NotificationProvider>().loadNotifications(
              auth.user!.uid,
            ),
            _loadUserStats(auth.user!.uid),
          ]);
        }
      }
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

  /// Load user statistics from Firebase
  Future<void> _loadUserStats(String userId) async {
    try {
      final user = context.read<UserProvider>().user;
      if (user != null) {
        // Load stats with timeout to prevent long loading
        final stats = await DatabaseService()
            .getUserStats(userId, user.role)
            .timeout(const Duration(seconds: 5));

        if (mounted) {
          setState(() {
            _userStats = stats;
            _isLoadingStats = false;
          });
        }
      }
    } catch (e) {
      // If loading fails, show default values
      if (mounted) {
        setState(() {
          _userStats = {
            'totalDonations': 0,
            'successfulMatches': 0,
            'totalFoodQuantity': 0,
            'uniqueRecipients': 0,
            'avgRating': 0.0,
            'successRate': 0,
          };
          _isLoadingStats = false;
        });
      }
    }
  }

  /// Refresh all data on the dashboard
  Future<void> _refreshData() async {
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      // Reload all data
      await Future.wait([
        context.read<UserProvider>().loadUser(auth.user!.uid),
        context.read<DonationProvider>().loadUserDonations(auth.user!.uid),
        context.read<AdvertisementProvider>().loadAdvertisements(),
        context.read<MatchingProvider>().loadDonorMatches(auth.user!.uid),
        context.read<NotificationProvider>().loadNotifications(auth.user!.uid),
        _loadUserStats(auth.user!.uid),
      ]);
    }
  }

  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.matches);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.myDonations);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.profile);
        break;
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

    // Check if user has donor role
    if (auth.selectedRole != 'donor') {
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
                'This dashboard is only for donors.',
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

    return Scaffold(
      body: RefreshIndicator(onRefresh: _refreshData, child: _buildHomePage()),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: 'donor',
      ),
    );
  }

  Widget _buildHomePage() {
    context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;
    final donationProvider = context.watch<DonationProvider>();
    final advertisementProvider = context.watch<AdvertisementProvider>();

    // Show loading if user data is not loaded yet
    if (userProvider.isLoading || user == null || _isLoadingData) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      decoration: const BoxDecoration(gradient: EnhancedTheme.softGradient),
      child: Column(
        children: [
          // Enhanced App Bar
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: EnhancedTheme.spacingL,
              vertical: EnhancedTheme.spacingM,
            ),
            decoration: BoxDecoration(
              gradient: EnhancedTheme.primaryGradient,
              boxShadow: EnhancedTheme.greenShadow,
            ),
            child: Row(
              children: [
                // Enhanced Welcome Section
                Container(
                  padding: const EdgeInsets.all(EnhancedTheme.spacingS),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: EnhancedTheme.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome Back!',
                        style: EnhancedTheme.bodyMedium.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      Text(
                        user.name,
                        style: EnhancedTheme.heading3.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // Enhanced Notification Button
                Consumer<NotificationProvider>(
                  builder: (context, notificationProvider, child) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(
                          EnhancedTheme.radiusM,
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          IconButton(
                            icon: Icon(
                              notificationProvider.unreadCount > 0
                                  ? Icons.notifications
                                  : Icons.notifications_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.notificationList,
                              );
                            },
                          ),
                          if (notificationProvider.unreadCount > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: EnhancedTheme.errorColor,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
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
                                      : notificationProvider.unreadCount
                                            .toString(),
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

                const SizedBox(width: EnhancedTheme.spacingS),

                // Enhanced Profile Avatar
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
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
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: user.profileImageUrl == null
                        ? const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 20,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: ResponsiveWrapper(
              mobile: _buildMobileLayout(
                advertisementProvider,
                donationProvider,
              ),
              tablet: _buildTabletLayout(
                advertisementProvider,
                donationProvider,
              ),
              desktop: _buildDesktopLayout(
                advertisementProvider,
                donationProvider,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: EnhancedTheme.spacingM),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                gradient: EnhancedTheme.primaryGradient,
                borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                boxShadow: EnhancedTheme.greenShadow,
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.createDonation);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                  ),
                ),
                icon: const Icon(Icons.restaurant, size: 20),
                label: const Text(
                  'Add Surplus Food',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          const SizedBox(width: EnhancedTheme.spacingM),
          Expanded(
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                border: Border.all(color: EnhancedTheme.primaryGreen, width: 2),
                boxShadow: EnhancedTheme.softShadow,
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.createAdvertisement);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: EnhancedTheme.primaryGreen,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                  ),
                ),
                icon: const Icon(Icons.campaign, size: 20),
                label: const Text(
                  'Create Ad',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationSummary(DonationProvider donationProvider) {
    // Only count truly active donations (available AND not expired)
    final activeDonations = donationProvider.userDonations
        .where(
          (d) =>
              d.status == 'available' && d.expiryDate.isAfter(DateTime.now()),
        )
        .length;
    final totalDonations = donationProvider.userDonations.length;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Active Donations',
            activeDonations.toString(),
            Icons.inventory,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            'Donation History',
            totalDonations.toString(),
            Icons.history,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return EnhancedCard(
      padding: const EdgeInsets.all(EnhancedTheme.spacingM),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(EnhancedTheme.spacingM),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: EnhancedTheme.spacingM),
          Text(value, style: EnhancedTheme.heading2.copyWith(color: color)),
          const SizedBox(height: EnhancedTheme.spacingXS),
          Text(
            title,
            style: EnhancedTheme.bodySmall.copyWith(
              color: EnhancedTheme.mediumGray,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveDonations(DonationProvider donationProvider) {
    // Only show truly active donations (available AND not expired)
    final activeDonations = donationProvider.userDonations
        .where(
          (d) =>
              d.status == 'available' && d.expiryDate.isAfter(DateTime.now()),
        )
        .take(3)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EnhancedSectionHeader(
          title: 'Active Donations',
          subtitle: 'Your current food donations',
          icon: Icons.inventory,
        ),
        if (activeDonations.isEmpty)
          EnhancedCard(
            child: Column(
              children: [
                Icon(
                  Icons.restaurant_menu,
                  size: 48,
                  color: EnhancedTheme.mediumGray,
                ),
                const SizedBox(height: EnhancedTheme.spacingM),
                Text(
                  'No Active Donations',
                  style: EnhancedTheme.heading3.copyWith(
                    color: EnhancedTheme.mediumGray,
                  ),
                ),
                const SizedBox(height: EnhancedTheme.spacingS),
                Text(
                  'Start by adding your surplus food to help the community',
                  style: EnhancedTheme.bodyMedium.copyWith(
                    color: EnhancedTheme.mediumGray,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...activeDonations.map((donation) => _buildDonationCard(donation)),
      ],
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
    return EnhancedCard(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.donationDetails,
          arguments: {'donationId': donation.id},
        );
      },
      child: Row(
        children: [
          // Enhanced responsive image container
          ResponsiveImageWidget(
            imageUrl: donation.imageUrl,
            width: 60,
            height: 60,
            borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
            placeholder: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: EnhancedTheme.primaryGradient,
                borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                color: Colors.white,
                size: 24,
              ),
            ),
            errorWidget: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: EnhancedTheme.primaryGradient,
                borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: EnhancedTheme.spacingM),
          // Enhanced content section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  donation.foodName,
                  style: EnhancedTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: EnhancedTheme.darkGray,
                  ),
                ),
                const SizedBox(height: EnhancedTheme.spacingXS),
                Text(
                  '${donation.quantity} ${donation.quantityType}',
                  style: EnhancedTheme.bodyMedium.copyWith(
                    color: EnhancedTheme.mediumGray,
                  ),
                ),
                const SizedBox(height: EnhancedTheme.spacingS),
                EnhancedChip(
                  label: 'Available',
                  color: EnhancedTheme.primaryGreen,
                ),
              ],
            ),
          ),
          // Enhanced arrow icon
          Container(
            padding: const EdgeInsets.all(EnhancedTheme.spacingS),
            decoration: BoxDecoration(
              color: EnhancedTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(EnhancedTheme.radiusS),
            ),
            child: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: EnhancedTheme.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImpactStats() {
    if (_isLoadingStats) {
      // Show skeleton loader with immediate display
      final skeletonMetrics = [
        ImpactMetric(
          value: '0',
          label: 'Total Donations',
          icon: Icons.inventory_2,
          color: EnhancedTheme.primaryGreen,
        ),
        ImpactMetric(
          value: '0',
          label: 'Completed',
          icon: Icons.check_circle,
          color: EnhancedTheme.infoColor,
        ),
        ImpactMetric(
          value: '0',
          label: 'Portions Shared',
          icon: Icons.restaurant,
          color: EnhancedTheme.warningColor,
        ),
      ];

      return ImpactSquares(
        metrics: skeletonMetrics,
        style: ImpactSquareStyle.modern,
        maxItemsPerRow: 3,
        title: 'Your Impact',
        titleStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      );
    }

    // Use real Firebase data
    final totalDonations = _userStats['totalDonations'] ?? 0;
    final successfulMatches = _userStats['successfulMatches'] ?? 0;
    final totalFoodQuantity = _userStats['totalFoodQuantity'] ?? 0;
    final uniqueRecipients = _userStats['uniqueRecipients'] ?? 0;
    final avgRating = _userStats['avgRating'] ?? 0.0;
    final successRate = _userStats['successRate'] ?? 0;

    final metrics = [
      ImpactMetric(
        value: totalDonations.toString(),
        label: 'Total Donations',
        icon: Icons.inventory_2,
        color: const Color(0xFF4CAF50),
      ),
      ImpactMetric(
        value: successfulMatches.toString(),
        label: 'Completed',
        icon: Icons.check_circle,
        color: const Color(0xFF2196F3),
      ),
      ImpactMetric(
        value: '$totalFoodQuantity',
        label: 'Portions Shared',
        icon: Icons.restaurant,
        color: const Color(0xFFFF9800),
      ),
      ImpactMetric(
        value: uniqueRecipients.toString(),
        label: 'People Helped',
        icon: Icons.people,
        color: const Color(0xFF9C27B0),
      ),
      ImpactMetric(
        value: avgRating > 0 ? avgRating.toStringAsFixed(1) : '0.0',
        label: 'Avg Rating',
        icon: Icons.star,
        color: const Color(0xFFFFC107),
      ),
      ImpactMetric(
        value: '$successRate%',
        label: 'Success Rate',
        icon: Icons.trending_up,
        color: const Color(0xFFE91E63),
      ),
    ];

    return ImpactSquares(
      metrics: metrics,
      style: ImpactSquareStyle.gradient,
      maxItemsPerRow: 3,
      title: 'Your Impact',
      titleStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildAdvertisementBanner() {
    return Consumer<AdvertisementProvider>(
      builder: (context, adProvider, child) {
        final advertisements = adProvider.getFeaturedAdvertisements();

        return AdvertisementBanner(
          advertisements: advertisements,
          height: 220,
          autoPlay: true,
          autoPlayInterval: const Duration(seconds: 4),
        );
      },
    );
  }

  Widget _buildMobileLayout(
    AdvertisementProvider advertisementProvider,
    DonationProvider donationProvider,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Advertisement Banner
          _buildAdvertisementBanner(),
          const SizedBox(height: 24),

          // Action Buttons
          _buildActionButtons(),
          const SizedBox(height: 24),

          // Donation Summary
          _buildDonationSummary(donationProvider),
          const SizedBox(height: 24),

          // Active Donations
          _buildActiveDonations(donationProvider),
          const SizedBox(height: 24),

          // Impact Stats
          _buildImpactStats(),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(
    AdvertisementProvider advertisementProvider,
    DonationProvider donationProvider,
  ) {
    return ResponsiveContainer(
      maxWidth: 800,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Advertisement Banner
            _buildAdvertisementBanner(),
            const SizedBox(height: 32),

            // Action Buttons
            _buildActionButtons(),
            const SizedBox(height: 32),

            // Donation Summary and Active Donations in Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: _buildDonationSummary(donationProvider),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: _buildActiveDonations(donationProvider),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Impact Stats
            _buildImpactStats(),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(
    AdvertisementProvider advertisementProvider,
    DonationProvider donationProvider,
  ) {
    return ResponsiveContainer(
      maxWidth: 1200,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Advertisement Banner and Action Buttons
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _buildAdvertisementBanner()),
                const SizedBox(width: 32),
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      _buildActionButtons(),
                      const SizedBox(height: 24),
                      _buildDonationSummary(donationProvider),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Bottom Row: Active Donations and Impact Stats
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildActiveDonations(donationProvider),
                ),
                const SizedBox(width: 32),
                Expanded(flex: 1, child: _buildImpactStats()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
