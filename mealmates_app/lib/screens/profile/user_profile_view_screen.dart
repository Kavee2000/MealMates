import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../models/thank_you_post.dart';
import '../../services/database_service.dart';
import '../../services/thank_you_post_service.dart';
import '../../config/colors.dart';
import '../../config/enhanced_theme.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/thank_you_post_card.dart';
import '../../widgets/impact_squares.dart';
import '../../config/routes.dart';

class UserProfileViewScreen extends StatefulWidget {
  final String userId;
  final String userRole; // 'donor' or 'recipient'

  const UserProfileViewScreen({
    super.key,
    required this.userId,
    required this.userRole,
  });

  @override
  State<UserProfileViewScreen> createState() => _UserProfileViewScreenState();
}

class _UserProfileViewScreenState extends State<UserProfileViewScreen> {
  UserModel? _user;
  Map<String, dynamic> _userStats = {};
  bool _isLoading = true;
  bool _isLoadingStats = true;
  final int _currentIndex = 3; // Profile tab index
  List<ThankYouPost> _thankYouPosts = [];
  bool _isLoadingPosts = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _loadThankYouPosts();
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load user data
      await context.read<UserProvider>().loadUser(widget.userId);
      final user = context.read<UserProvider>().user;

      if (user != null) {
        setState(() {
          _user = user;
          _isLoading = false;
        });

        // Load user statistics
        await _loadUserStats();
      } else {
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User not found'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadUserStats() async {
    try {
      setState(() {
        _isLoadingStats = true;
      });

      // Debug: Print user information
      // Loading stats for user

      final databaseService = DatabaseService();
      // Use the user's actual role from the database, not the passed parameter
      final actualUserRole = _user?.role ?? widget.userRole;
      // Using actual user role from database

      final stats = await databaseService.getUserStats(
        widget.userId,
        actualUserRole,
      );

      setState(() {
        _userStats = stats;
        _isLoadingStats = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingStats = false;
      });
    }
  }

  Future<void> _loadThankYouPosts() async {
    if (_user == null) return;

    setState(() {
      _isLoadingPosts = true;
    });

    try {
      List<ThankYouPost> posts;

      if (widget.userRole == 'recipient') {
        posts = await ThankYouPostService.getPostsByRecipient(_user!.id);
      } else {
        posts = await ThankYouPostService.getPostsByDonor(_user!.id);
      }

      if (mounted) {
        setState(() {
          _thankYouPosts = posts;
          _isLoadingPosts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingPosts = false;
        });
      }
    }
  }

  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        // Home - navigate to appropriate dashboard
        final auth = context.read<AuthProvider>();
        if (auth.userRole == 'donor') {
          Navigator.pushReplacementNamed(context, AppRoutes.donorDashboard);
        } else {
          Navigator.pushReplacementNamed(context, AppRoutes.recipientDashboard);
        }
        break;
      case 1:
        // Matches/Requests
        final auth = context.read<AuthProvider>();
        if (auth.userRole == 'donor') {
          Navigator.pushNamed(context, AppRoutes.matches);
        } else {
          Navigator.pushNamed(context, AppRoutes.myRequests);
        }
        break;
      case 2:
        // Find Food/My Donations
        final auth = context.read<AuthProvider>();
        if (auth.userRole == 'donor') {
          Navigator.pushNamed(context, AppRoutes.myDonations);
        } else {
          Navigator.pushNamed(context, AppRoutes.findFood);
        }
        break;
      case 3:
        // Profile - already on profile, do nothing
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${_user?.name ?? 'User'}\'s Profile'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadUserProfile();
        },
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _user == null
            ? const Center(
                child: Text(
                  'User not found',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Profile Header
                    _buildProfileHeader(),
                    const SizedBox(height: 24),

                    // Stats Section
                    _buildStatsSection(),
                    const SizedBox(height: 24),

                    // Bio Section
                    if (_user!.bio != null && _user!.bio!.isNotEmpty) ...[
                      _buildBioSection(),
                      const SizedBox(height: 24),
                    ],

                    // Contact Information
                    _buildContactSection(),
                    const SizedBox(height: 24),

                    // Impact Section
                    _buildImpactSection(),
                    const SizedBox(height: 24),

                    // Thank You Posts Section
                    _buildThankYouPostsSection(),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: auth.userRole ?? 'donor',
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Picture
            CircleAvatar(
              radius: 50,
              backgroundImage:
                  _user!.profileImageUrl != null &&
                      _user!.profileImageUrl!.isNotEmpty
                  ? NetworkImage(_user!.profileImageUrl!)
                  : null,
              child:
                  _user!.profileImageUrl == null ||
                      _user!.profileImageUrl!.isEmpty
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              _user!.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // Location
            if (_user!.address != null && _user!.address!.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    _user!.address!,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            // Role Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary),
              ),
              child: Text(
                widget.userRole == 'donor' ? 'Food Donor' : 'Food Recipient',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Verification Badge
            if (_user!.isVerified) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified, color: Colors.green, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Verified',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    if (_isLoadingStats) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'Statistics',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.star,
                    label: 'Rating',
                    value: _user!.rating.toStringAsFixed(1),
                    subtitle: '${_user!.totalRatings} reviews',
                    color: Colors.amber,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.calendar_today,
                    label: 'Member Since',
                    value: _formatDate(_user!.createdAt),
                    subtitle: '${_getDaysSince(_user!.createdAt)} days',
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBioSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'About',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _user!.bio!,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contact Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_user!.phoneNumber != null && _user!.phoneNumber!.isNotEmpty)
              _buildContactItem(
                icon: Icons.phone,
                label: 'Phone',
                value: _user!.phoneNumber!,
                onTap: () => _callUser(),
              ),
            if (_user!.email.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildContactItem(
                icon: Icons.email,
                label: 'Email',
                value: _user!.email,
                onTap: () => _emailUser(),
              ),
            ],
            if (_user!.address != null && _user!.address!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildContactItem(
                icon: Icons.location_on,
                label: 'Address',
                value: _user!.address!,
                onTap: () => _openLocation(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(value, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildImpactSection() {
    if (_isLoadingStats) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'Impact',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      );
    }

    // Use the user's actual role from the database
    final actualUserRole = _user?.role ?? widget.userRole;
    final isDonor = actualUserRole == 'donor';

    // Ensure we have valid data with proper fallbacks
    final mealsDonated =
        (_userStats['estimatedMealsProvided'] as num?)?.toInt() ?? 0;
    final mealsReceived =
        (_userStats['estimatedMealsReceived'] as num?)?.toInt() ?? 0;
    final moneySaved =
        (_userStats['estimatedSavings'] as num?)?.toDouble() ?? 0.0;
    final uniqueConnections = isDonor
        ? (_userStats['uniqueRecipients'] as num?)?.toInt() ?? 0
        : (_userStats['uniqueDonors'] as num?)?.toInt() ?? 0;

    // Additional real statistics from database with proper type casting
    final totalDonations = (_userStats['totalDonations'] as num?)?.toInt() ?? 0;
    final totalReceived = (_userStats['totalReceived'] as num?)?.toInt() ?? 0;
    final successRate = (_userStats['successRate'] as num?)?.toInt() ?? 0;
    final avgRating = (_userStats['avgRating'] as num?)?.toDouble() ?? 0.0;
    final ratingCount = (_userStats['ratingCount'] as num?)?.toInt() ?? 0;

    // Check if user has any data
    final hasData =
        mealsDonated > 0 ||
        mealsReceived > 0 ||
        uniqueConnections > 0 ||
        totalDonations > 0 ||
        totalReceived > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Community Impact',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (!hasData) ...[
              // Show message when no data is available
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  children: [
                    Icon(
                      isDonor ? Icons.restaurant_menu : Icons.food_bank,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isDonor ? 'No donations yet' : 'No requests yet',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isDonor
                          ? 'Start donating food to help your community!'
                          : 'Start requesting food to see your impact here!',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Use LayoutBuilder to make responsive and prevent overflow
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWideScreen = constraints.maxWidth > 600;
                  final maxItemsPerRow = isWideScreen ? 3 : 2;

                  return ImpactSquares(
                    metrics: [
                      ImpactMetric(
                        value: isDonor
                            ? mealsDonated.toString()
                            : mealsReceived.toString(),
                        label: isDonor ? 'Meals Donated' : 'Meals Received',
                        icon: Icons.restaurant_menu,
                        color: EnhancedTheme.primaryGreen,
                      ),
                      ImpactMetric(
                        value: uniqueConnections.toString(),
                        label: isDonor
                            ? 'Recipients Helped'
                            : 'Donors Connected',
                        icon: Icons.people,
                        color: EnhancedTheme.infoColor,
                      ),
                      ImpactMetric(
                        value: 'Rs.${moneySaved.toStringAsFixed(0)}',
                        label: isDonor ? 'Value Donated' : 'Money Saved',
                        icon: Icons.savings,
                        color: EnhancedTheme.warningColor,
                      ),
                      ImpactMetric(
                        value: isDonor
                            ? totalDonations.toString()
                            : totalReceived.toString(),
                        label: isDonor ? 'Total Donations' : 'Total Received',
                        icon: Icons.trending_up,
                        color: EnhancedTheme.accentGreen,
                      ),
                      ImpactMetric(
                        value: avgRating > 0
                            ? avgRating.toStringAsFixed(1)
                            : 'N/A',
                        label: 'Avg Rating',
                        icon: Icons.star,
                        color: const Color(0xFFFFC107),
                      ),
                      if (isDonor)
                        ImpactMetric(
                          value: '$successRate%',
                          label: 'Success Rate',
                          icon: Icons.check_circle,
                          color: EnhancedTheme.primaryGreen,
                        ),
                    ],
                    style: ImpactSquareStyle.elevated,
                    maxItemsPerRow: maxItemsPerRow,
                    padding: EdgeInsets.zero,
                  );
                },
              ),
              if (ratingCount > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Text(
                    'Based on ${ratingCount} review${ratingCount == 1 ? '' : 's'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  int _getDaysSince(DateTime date) {
    return DateTime.now().difference(date).inDays;
  }

  void _callUser() {
    // Implement phone call functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Call functionality not implemented')),
    );
  }

  void _emailUser() {
    // Implement email functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email functionality not implemented')),
    );
  }

  void _openLocation() {
    // Implement location opening functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Location functionality not implemented')),
    );
  }

  Widget _buildThankYouPostsSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  widget.userRole == 'recipient'
                      ? Icons.favorite
                      : Icons.volunteer_activism,
                  color: const Color(0xFF4CAF50),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.userRole == 'recipient'
                        ? 'Thank You Posts'
                        : 'Thank You Posts from Recipients',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_isLoadingPosts)
              const Center(child: CircularProgressIndicator())
            else if (_thankYouPosts.isEmpty)
              _buildEmptyPostsState()
            else
              _buildPostsPreview(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyPostsState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(
            widget.userRole == 'recipient'
                ? Icons.post_add
                : Icons.favorite_border,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            widget.userRole == 'recipient'
                ? 'No thank you posts yet'
                : 'No thank you posts from recipients yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.userRole == 'recipient'
                ? 'This user hasn\'t created any thank you posts yet'
                : 'Thank you posts from recipients will appear here when they create posts',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildPostsPreview() {
    // Show up to 2 recent posts
    final previewPosts = _thankYouPosts.take(2).toList();

    return Column(
      children: [
        ...previewPosts.map(
          (post) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ThankYouPostCard(
              post: post,
              showDonorInfo: true,
              showSharingStatus:
                  false, // Don't show sharing controls on view profile
            ),
          ),
        ),
        if (_thankYouPosts.length > 2)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                // Could navigate to a full posts view if needed
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Showing ${_thankYouPosts.length} total posts',
                    ),
                    backgroundColor: Colors.blue,
                  ),
                );
              },
              child: Text('View All ${_thankYouPosts.length} Posts'),
            ),
          ),
      ],
    );
  }
}
