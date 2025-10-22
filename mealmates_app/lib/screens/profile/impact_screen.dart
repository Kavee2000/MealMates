import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/database_service.dart';
import '../../services/social_sharing_service.dart';
import '../../config/colors.dart';
import '../../widgets/impact_squares.dart';

class ImpactScreen extends StatefulWidget {
  const ImpactScreen({super.key});

  @override
  State<ImpactScreen> createState() => _ImpactScreenState();
}

class _ImpactScreenState extends State<ImpactScreen> {
  Map<String, dynamic> _impactData = {};
  bool _isLoading = true;
  String _userRole = '';

  @override
  void initState() {
    super.initState();
    _loadImpactData();
  }

  Future<void> _loadImpactData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        _userRole = auth.userRole ?? 'donor';

        final databaseService = DatabaseService();

        if (_userRole == 'donor') {
          _impactData = await databaseService.getUserStats(
            auth.user!.uid,
            'donor',
          );
        } else {
          _impactData = await databaseService.getUserStats(
            auth.user!.uid,
            'recipient',
          );
        }
      }
    } catch (e) {
      // Handle error silently - impact data is not critical for app functionality
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Impact Analytics'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadImpactData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildImpactStats(),
                    const SizedBox(height: 24),
                    _buildAchievements(),
                    const SizedBox(height: 24),
                    _buildCommunityImpact(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    final isDonor = _userRole == 'donor';
    final title = isDonor ? 'Your Donation Impact' : 'Your Food Journey';
    final subtitle = isDonor
        ? 'See how your donations are making a difference'
        : 'Track your savings, connections, and community impact';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isDonor ? Icons.favorite : Icons.people,
            color: Colors.white,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildImpactStats() {
    final isDonor = _userRole == 'donor';

    if (isDonor) {
      return _buildDonorStats();
    } else {
      return _buildRecipientStats();
    }
  }

  Widget _buildDonorStats() {
    final totalDonations = _impactData['totalDonations'] ?? 0;
    final peopleHelped = _impactData['peopleHelped'] ?? 0;
    final mealsProvided = _impactData['estimatedMealsProvided'] ?? 0;
    final successRate = _impactData['successRate'] ?? 0;
    final avgRating = _impactData['avgRating'] ?? 0.0;
    final uniqueRecipients = _impactData['uniqueRecipients'] ?? 0;
    final donationStreak = _impactData['donationStreak'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Role indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.volunteer_activism,
                size: 16,
                color: Colors.green[700],
              ),
              const SizedBox(width: 6),
              Text(
                'Food Donor',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Your Donation Impact',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ImpactSquares(
          metrics: [
            ImpactMetric(
              value: totalDonations.toString(),
              label: 'Total Donations',
              icon: Icons.inventory,
              color: Colors.blue,
            ),
            ImpactMetric(
              value: peopleHelped.toString(),
              label: 'People Helped',
              icon: Icons.people,
              color: Colors.green,
            ),
            ImpactMetric(
              value: mealsProvided.toString(),
              label: 'Meals Provided',
              icon: Icons.restaurant,
              color: Colors.orange,
            ),
            ImpactMetric(
              value: '$successRate%',
              label: 'Success Rate',
              icon: Icons.trending_up,
              color: Colors.purple,
            ),
            ImpactMetric(
              value: uniqueRecipients.toString(),
              label: 'Unique Recipients',
              icon: Icons.favorite,
              color: Colors.red,
            ),
            ImpactMetric(
              value: '$donationStreak days',
              label: 'Donation Streak',
              icon: Icons.local_fire_department,
              color: Colors.amber,
            ),
          ],
          style: ImpactSquareStyle.card,
          maxItemsPerRow: 2,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),
        _buildRatingCard(avgRating),
      ],
    );
  }

  Widget _buildRecipientStats() {
    final totalReceived = _impactData['totalReceived'] ?? 0;
    final mealsReceived = _impactData['estimatedMealsReceived'] ?? 0;
    final moneySaved = _impactData['estimatedSavings'] ?? 0.0;
    final uniqueDonors = _impactData['uniqueDonors'] ?? 0;
    final avgRating = _impactData['avgRating'] ?? 0.0;
    final requestStreak = _impactData['requestStreak'] ?? 0;
    final totalFoodReceived = _impactData['totalFoodReceived'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Role indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.restaurant, size: 16, color: Colors.blue[700]),
              const SizedBox(width: 6),
              Text(
                'Food Recipient',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Your Food Journey & Impact',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ImpactSquares(
          metrics: [
            ImpactMetric(
              value: mealsReceived.toString(),
              label: 'Meals Received',
              icon: Icons.restaurant,
              color: Colors.green,
            ),
            ImpactMetric(
              value: 'Rs.${moneySaved.toStringAsFixed(0)}',
              label: 'Money Saved',
              icon: Icons.savings,
              color: Colors.blue,
            ),
            ImpactMetric(
              value: '$totalFoodReceived',
              label: 'Food Portions',
              icon: Icons.inventory,
              color: Colors.orange,
            ),
            ImpactMetric(
              value: uniqueDonors.toString(),
              label: 'Donors Met',
              icon: Icons.people,
              color: Colors.purple,
            ),
            ImpactMetric(
              value: '$requestStreak days',
              label: 'Active Streak',
              icon: Icons.local_fire_department,
              color: Colors.amber,
            ),
            ImpactMetric(
              value: totalReceived > 0
                  ? '${((totalReceived / (totalReceived + 2)) * 100).round()}%'
                  : '0%',
              label: 'Request Success',
              icon: Icons.trending_up,
              color: Colors.teal,
            ),
          ],
          style: ImpactSquareStyle.minimal,
          maxItemsPerRow: 2,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),
        _buildRecipientRatingCard(avgRating, totalReceived),
      ],
    );
  }

  Widget _buildRatingCard(double rating) {
    final ratingCount = _impactData['ratingCount'] ?? 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.star, size: 48, color: Colors.amber),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Community Rating',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const Text(
                        '/ 5.0',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < rating.floor() ? Icons.star : Icons.star_border,
                        size: 20,
                        color: Colors.amber,
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ratingCount > 0
                        ? 'Based on $ratingCount community reviews'
                        : 'No ratings yet',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipientRatingCard(double rating, int totalReceived) {
    final ratingCount = _impactData['ratingCount'] ?? 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.people, size: 48, color: Colors.blue),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Community Trust Score',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const Text(
                        '/ 5.0',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < rating.floor() ? Icons.star : Icons.star_border,
                        size: 20,
                        color: Colors.amber,
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ratingCount > 0
                        ? 'Based on $ratingCount community reviews'
                        : 'No ratings yet',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalReceived successful food requests',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievements() {
    final achievements = _getAchievements();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Achievements',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(
                  achievement['icon'],
                  color: achievement['unlocked'] ? Colors.amber : Colors.grey,
                  size: 32,
                ),
                title: Text(
                  achievement['title'],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: achievement['unlocked'] ? Colors.black : Colors.grey,
                  ),
                ),
                subtitle: Text(
                  achievement['description'],
                  style: TextStyle(
                    color: achievement['unlocked']
                        ? Colors.grey[600]
                        : Colors.grey[400],
                  ),
                ),
                trailing: achievement['unlocked']
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.lock, color: Colors.grey),
              ),
            );
          },
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getAchievements() {
    final isDonor = _userRole == 'donor';

    if (isDonor) {
      final totalDonations = _impactData['totalDonations'] ?? 0;
      final peopleHelped = _impactData['peopleHelped'] ?? 0;
      final donationStreak = _impactData['donationStreak'] ?? 0;
      final avgRating = _impactData['avgRating'] ?? 0.0;

      return [
        {
          'title': 'First Donation',
          'description': 'Make your first donation',
          'icon': Icons.favorite,
          'unlocked': totalDonations >= 1,
        },
        {
          'title': 'Helping Hand',
          'description': 'Help 5 people',
          'icon': Icons.people,
          'unlocked': peopleHelped >= 5,
        },
        {
          'title': 'Community Hero',
          'description': 'Help 25 people',
          'icon': Icons.emoji_events,
          'unlocked': peopleHelped >= 25,
        },
        {
          'title': 'Consistent Donor',
          'description': 'Donate for 7 consecutive days',
          'icon': Icons.local_fire_department,
          'unlocked': donationStreak >= 7,
        },
        {
          'title': 'Highly Rated',
          'description': 'Maintain 4.5+ rating',
          'icon': Icons.star,
          'unlocked': avgRating >= 4.5,
        },
      ];
    } else {
      final mealsReceived = _impactData['estimatedMealsReceived'] ?? 0;
      final requestStreak = _impactData['requestStreak'] ?? 0;
      final avgRating = _impactData['avgRating'] ?? 0.0;
      final uniqueDonors = _impactData['uniqueDonors'] ?? 0;
      final moneySaved = _impactData['estimatedSavings'] ?? 0.0;

      return [
        {
          'title': 'First Meal',
          'description': 'Receive your first meal',
          'icon': Icons.restaurant,
          'unlocked': mealsReceived >= 1,
        },
        {
          'title': 'Food Saver',
          'description': 'Save Rs.2,500 on food',
          'icon': Icons.savings,
          'unlocked': moneySaved >= 2500,
        },
        {
          'title': 'Community Builder',
          'description': 'Connect with 3 donors',
          'icon': Icons.people,
          'unlocked': uniqueDonors >= 3,
        },
        {
          'title': 'Regular Member',
          'description': 'Receive 25 meals',
          'icon': Icons.emoji_events,
          'unlocked': mealsReceived >= 25,
        },
        {
          'title': 'Consistent User',
          'description': 'Active for 7 consecutive days',
          'icon': Icons.local_fire_department,
          'unlocked': requestStreak >= 7,
        },
        {
          'title': 'Trusted Recipient',
          'description': 'Maintain 4.5+ trust score',
          'icon': Icons.star,
          'unlocked': avgRating >= 4.5,
        },
        {
          'title': 'Food Hero',
          'description': 'Save Rs.10,000 on food',
          'icon': Icons.eco,
          'unlocked': moneySaved >= 10000,
        },
        {
          'title': 'Community Champion',
          'description': 'Connect with 10 donors',
          'icon': Icons.groups,
          'unlocked': uniqueDonors >= 10,
        },
      ];
    }
  }

  Widget _buildCommunityImpact() {
    final isDonor = _userRole == 'donor';
    final title = isDonor ? 'Community Impact' : 'Your Community Journey';
    final description = isDonor
        ? 'Your donations are helping build a stronger, more connected community.'
        : 'You\'re part of a sustainable food community, reducing waste and building connections.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  isDonor ? Icons.favorite : Icons.people,
                  size: 48,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  description,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Share impact on social media
                    _shareImpact();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Share My Impact'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _shareImpact() async {
    try {
      final auth = context.read<AuthProvider>();
      final userName = auth.user?.displayName ?? 'User';

      // Get impact data
      final donationsCount = _impactData['totalDonations'] ?? 0;
      final peopleHelped = _impactData['peopleHelped'] ?? 0;
      final moneySaved = _impactData['estimatedSavings'] ?? 0.0;

      await SocialSharingService.shareImpact(
        userName: userName,
        donationsCount: donationsCount,
        peopleHelped: peopleHelped,
        moneySaved: moneySaved,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Impact shared successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing impact: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
