import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/thank_you_post_service.dart';
import '../../models/user_model.dart';
import '../../models/thank_you_post.dart';
import '../../config/routes.dart';
import '../../config/colors.dart';
import '../../l10n/app_localizations.dart';
import '../splash_screen_new.dart';
import '../post_sharing_request_screen.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/thank_you_post_card.dart';
import '../../config/enhanced_theme.dart';
import '../../widgets/enhanced_components.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  final int _currentIndex = 3; // Profile tab index
  List<ThankYouPost> _thankYouPosts = [];
  bool _isLoadingPosts = false;
  bool _hasLoadedOnce = false;

  @override
  void initState() {
    super.initState();
    // Defer loading to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserStats();
      _loadThankYouPosts();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh thank you posts when returning to the profile screen
    if (_hasLoadedOnce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadThankYouPosts();
      });
    }
  }

  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        final auth = context.read<AuthProvider>();
        final route = auth.userRole == 'donor'
            ? AppRoutes.donorDashboard
            : AppRoutes.recipientDashboard;
        Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);
        break;
      case 1:
        final auth = context.read<AuthProvider>();
        if (auth.userRole == 'donor') {
          Navigator.pushNamed(context, AppRoutes.matches);
        } else {
          Navigator.pushNamed(context, AppRoutes.myRequests);
        }
        break;
      case 2:
        final auth = context.read<AuthProvider>();
        if (auth.userRole == 'donor') {
          Navigator.pushNamed(context, AppRoutes.myDonations);
        } else {
          Navigator.pushNamed(context, AppRoutes.findFood);
        }
        break;
      case 3:
        // Already on profile screen
        break;
    }
  }

  Future<void> _loadUserStats() async {
    final auth = context.read<AuthProvider>();

    if (auth.user != null) {
      try {
        // Ensure user data is loaded first
        await context.read<UserProvider>().loadUser(auth.user!.uid);
        final user = context.read<UserProvider>().user;

        // Use role from AuthProvider as primary source, fallback to UserProvider
        // final userRole = auth.userRole ?? user?.role ?? 'donor';

        if (user != null) {
          // final stats = await DatabaseService().getUserStats(
          //   auth.user!.uid,
          //   userRole,
          // );
          if (mounted) {
            setState(() {
              // _userStats = stats; // Removed unused field
              _isLoading = false;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadThankYouPosts() async {
    final auth = context.read<AuthProvider>();
    final user = context.read<UserProvider>().user;

    if (auth.user != null && user != null) {
      // Only set loading state if we're not in the middle of a build
      if (mounted) {
        setState(() {
          _isLoadingPosts = true;
        });
      }

      try {
        final userRole = user.role;
        List<ThankYouPost> posts;

        if (userRole == 'recipient') {
          posts = await ThankYouPostService.getPostsByRecipient(user.id);
        } else {
          posts = await ThankYouPostService.getPostsByDonor(user.id);
        }

        if (mounted) {
          setState(() {
            _thankYouPosts = posts;
            _isLoadingPosts = false;
            _hasLoadedOnce = true;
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final user = context.watch<UserProvider>().user;

    if (auth.user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.profile,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: 0.5,
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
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
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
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
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.settings, size: 20),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.settings);
              },
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                100,
              ), // Extra bottom padding for navigation
              child: Column(
                children: [
                  // Profile Header
                  _buildProfileHeader(user),
                  const SizedBox(height: 24),

                  // Stats Section
                  _buildStatsSection(user),
                  const SizedBox(height: 24),

                  // Thank You Posts Section (for recipients and donors)
                  _buildThankYouPostsSection(user),
                  const SizedBox(height: 24),

                  // Menu Items
                  _buildMenuItems(),
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: auth.userRole ?? user?.role ?? 'donor',
      ),
    );
  }

  Widget _buildProfileHeader(UserModel? user) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey.shade50],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            // Profile Picture with Edit Icon
            Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.1),
                        AppColors.secondary.withOpacity(0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.2),
                        spreadRadius: 0,
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.transparent,
                    backgroundImage:
                        user?.profileImageUrl != null &&
                            user?.profileImageUrl?.isNotEmpty == true
                        ? NetworkImage(user!.profileImageUrl!)
                        : null,
                    child:
                        user?.profileImageUrl == null ||
                            user?.profileImageUrl?.isEmpty == true
                        ? Icon(
                            Icons.person,
                            size: 60,
                            color: AppColors.primary.withOpacity(0.6),
                          )
                        : null,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.editProfile),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            spreadRadius: 0,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              user?.name ?? 'User',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            // Location
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  user?.address ?? 'Location not set',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              child: Consumer<AuthProvider>(
                builder: (context, auth, child) => Text(
                  (auth.userRole ?? user?.role ?? 'donor') == 'donor'
                      ? 'Food Donor'
                      : 'Food Recipient',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(UserModel? user) {
    if (user == null) return const SizedBox.shrink();

    final isDonor = user.role == 'donor';

    return EnhancedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnhancedSectionHeader(
            title: isDonor ? 'Donation Impact' : 'Community Journey',
            subtitle: isDonor
                ? 'Track your giving impact'
                : 'Your food sharing journey',
            icon: isDonor ? Icons.volunteer_activism : Icons.favorite,
          ),
          const SizedBox(height: EnhancedTheme.spacingM),

          // Impact Overview Button - Enhanced
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              gradient: EnhancedTheme.primaryGradient,
              borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
              boxShadow: EnhancedTheme.greenShadow,
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.impact);
              },
              icon: Icon(
                isDonor ? Icons.analytics : Icons.people,
                size: 20,
                color: Colors.white,
              ),
              label: Text(
                isDonor ? 'View My Impact' : 'View My Journey',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThankYouPostsSection(UserModel? user) {
    if (user == null) return const SizedBox.shrink();

    final userRole = user.role;
    final isRecipient = userRole == 'recipient';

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
                  isRecipient ? Icons.favorite : Icons.volunteer_activism,
                  color: const Color(0xFF4CAF50),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isRecipient
                        ? 'My Thank You Posts'
                        : 'Thank You Posts from Recipients',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                if (_thankYouPosts.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PostSharingRequestScreen(
                            currentUser: user,
                            isDonorView: !isRecipient,
                          ),
                        ),
                      );
                    },
                    child: const Text('View All'),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            if (_isLoadingPosts)
              const Center(child: CircularProgressIndicator())
            else if (_thankYouPosts.isEmpty)
              _buildEmptyPostsState(isRecipient)
            else
              _buildPostsPreview(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyPostsState(bool isRecipient) {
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
            isRecipient ? Icons.post_add : Icons.favorite_border,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            isRecipient
                ? 'No thank you posts yet'
                : 'No thank you posts from recipients yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isRecipient
                ? 'Create your first thank you post after receiving a donation'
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
              showSharingStatus: true,
            ),
          ),
        ),
        if (_thankYouPosts.length > 2)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                final user = context.read<UserProvider>().user;
                if (user != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PostSharingRequestScreen(
                        currentUser: user,
                        isDonorView: user.role != 'recipient',
                      ),
                    ),
                  );
                }
              },
              child: Text('View All ${_thankYouPosts.length} Posts'),
            ),
          ),
      ],
    );
  }

  Widget _buildMenuItems() {
    return Card(
      child: Column(
        children: [
          _buildMenuItem(
            icon: Icons.settings,
            title: 'Settings',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
          _buildMenuItem(
            icon: Icons.notifications,
            title: 'Notification Settings',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.notificationSettings);
            },
          ),
          _buildMenuItem(
            icon: Icons.help,
            title: 'Help & Support',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.help);
            },
          ),
          _buildMenuItem(
            icon: Icons.info,
            title: 'About',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.about);
            },
          ),
          _buildMenuItem(
            icon: Icons.logout,
            title: 'Log Out',
            onTap: _showLogoutDialog,
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.grey),
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.red : null),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Future<void> _showLogoutDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (result == true) {
      await context.read<AuthProvider>().signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfessionalSplashScreen(),
        ),
        (route) => false,
      );
    }
  }
}
