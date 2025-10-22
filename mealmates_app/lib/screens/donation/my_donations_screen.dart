import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donation_provider.dart';
import '../../providers/matching_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/donation_model.dart';
import '../../l10n/app_localizations.dart';
import '../../config/routes.dart';
import '../../services/database_service.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/impact_squares.dart';
import '../../config/enhanced_theme.dart';
import '../../widgets/enhanced_components.dart';

class MyDonationsScreen extends StatefulWidget {
  const MyDonationsScreen({super.key});

  @override
  State<MyDonationsScreen> createState() => _MyDonationsScreenState();
}

class _MyDonationsScreenState extends State<MyDonationsScreen> {
  Map<String, dynamic> _userStats = {};
  bool _isLoadingStats = true;
  final int _currentIndex = 2; // My Donations tab index for donors

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Load user data first
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      if (!mounted) return;
      final userProvider = context.read<UserProvider>();
      if (userProvider.user == null) {
        await userProvider.loadUser(auth.user!.uid);
      }

      // Load donations and stats
      await _loadDonations();
      await _loadUserStats();
    }
  }

  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.donorDashboard,
          (route) => false,
        );
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.matches);
        break;
      case 2:
        // Already on my donations screen
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.profile);
        break;
    }
  }

  Future<void> _loadDonations() async {
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      try {
        // Load user donations directly without waiting for user data
        if (!mounted) return;
        await context.read<DonationProvider>().loadUserDonations(
          auth.user!.uid,
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading donations: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _loadUserStats() async {
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      try {
        if (!mounted) return;
        final user = context.read<UserProvider>().user;
        if (user != null) {
          final stats = await DatabaseService().getUserStats(
            auth.user!.uid,
            user.role,
          );
          if (mounted) {
            setState(() {
              _userStats = stats;
              _isLoadingStats = false;
            });
          }
        } else {
          // User is null, stop loading
          if (mounted) {
            setState(() {
              _isLoadingStats = false;
            });
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoadingStats = false;
          });
        }
      }
    } else {
      // No auth user, stop loading
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final donationProvider = context.watch<DonationProvider>();

    if (auth.user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myDonations),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: donationProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : donationProvider.error != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading donations',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      donationProvider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadDonations,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Impact Stats
                    _buildImpactStats(donationProvider),
                    const SizedBox(height: 24),

                    // Donation History
                    _buildDonationHistory(donationProvider),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: 'donor', // This screen is only for donors
      ),
    );
  }

  Widget _buildImpactStats(DonationProvider donationProvider) {
    if (_isLoadingStats) {
      return EnhancedCard(
        child: Column(
          children: [
            EnhancedTheme.getLoadingIndicator(
              color: EnhancedTheme.primaryGreen,
            ),
            const SizedBox(height: EnhancedTheme.spacingM),
            Text(
              'Loading your stats...',
              style: EnhancedTheme.bodyMedium.copyWith(
                color: EnhancedTheme.mediumGray,
              ),
            ),
          ],
        ),
      );
    }

    final totalDonations = _userStats['totalDonations'] ?? 0;
    final successfulMatches = _userStats['successfulMatches'] ?? 0;
    final successRate = _userStats['successRate'] ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive layout based on screen width
        final isWideScreen = constraints.maxWidth > 600;
        final maxItemsPerRow = isWideScreen ? 3 : 2;

        return EnhancedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EnhancedSectionHeader(
                title: 'Donation Stats',
                subtitle: 'Your donation performance',
                icon: Icons.analytics,
              ),
              const SizedBox(height: EnhancedTheme.spacingM),
              // Remove Flexible to prevent unbounded constraints
              ImpactSquares(
                metrics: [
                  ImpactMetric(
                    value: totalDonations.toString(),
                    label: 'Total Donations',
                    icon: Icons.inventory,
                    color: EnhancedTheme.primaryGreen,
                  ),
                  ImpactMetric(
                    value: successfulMatches.toString(),
                    label: 'Successful',
                    icon: Icons.check_circle,
                    color: EnhancedTheme.infoColor,
                  ),
                  ImpactMetric(
                    value: '$successRate%',
                    label: 'Success Rate',
                    icon: Icons.trending_up,
                    color: EnhancedTheme.warningColor,
                  ),
                ],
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

  Widget _buildDonationHistory(DonationProvider donationProvider) {
    // Show all donations without any filtering
    final allDonations = donationProvider.userDonations.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EnhancedSectionHeader(
          title: 'My Donations',
          subtitle: 'Your donation history',
          icon: Icons.history,
        ),
        const SizedBox(height: EnhancedTheme.spacingM),

        if (donationProvider.isLoading)
          EnhancedCard(
            child: Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Loading donations...',
                  style: EnhancedTheme.bodyMedium.copyWith(
                    color: EnhancedTheme.mediumGray,
                  ),
                ),
              ],
            ),
          )
        else if (donationProvider.error != null)
          EnhancedCard(
            child: Column(
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: EnhancedTheme.spacingM),
                Text(
                  'Error loading donations',
                  style: EnhancedTheme.heading3.copyWith(color: Colors.red),
                ),
                const SizedBox(height: EnhancedTheme.spacingS),
                Text(
                  donationProvider.error!,
                  style: EnhancedTheme.bodyMedium.copyWith(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadDonations,
                  child: const Text('Retry'),
                ),
              ],
            ),
          )
        else if (allDonations.isEmpty)
          EnhancedCard(
            child: Column(
              children: [
                Icon(
                  Icons.inventory,
                  size: 64,
                  color: EnhancedTheme.mediumGray,
                ),
                const SizedBox(height: EnhancedTheme.spacingM),
                Text(
                  'No donations yet',
                  style: EnhancedTheme.heading3.copyWith(
                    color: EnhancedTheme.mediumGray,
                  ),
                ),
                const SizedBox(height: EnhancedTheme.spacingS),
                Text(
                  'Create a donation to get started',
                  style: EnhancedTheme.bodyMedium.copyWith(
                    color: EnhancedTheme.mediumGray,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          Column(
            children: allDonations
                .map((donation) => _buildDonationCard(donation))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
    // Check if donation is active (available and not expired)
    final isActive =
        donation.status == 'available' &&
        donation.expiryDate.isAfter(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: InkWell(
        onTap: () {
          // Navigate to donation details
          Navigator.pushNamed(
            context,
            AppRoutes.donationDetails,
            arguments: {'donationId': donation.id},
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with food info and edit icon
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child:
                        donation.imageUrl != null &&
                            donation.imageUrl!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              donation.imageUrl!,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(
                                          0xFF4CAF50,
                                        ).withOpacity(0.1),
                                        const Color(
                                          0xFF4CAF50,
                                        ).withOpacity(0.2),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.restaurant_menu,
                                    color: const Color(0xFF4CAF50),
                                    size: 24,
                                  ),
                                );
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          value:
                                              loadingProgress
                                                      .expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                              : null,
                                        ),
                                      ),
                                    );
                                  },
                            ),
                          )
                        : Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF4CAF50).withOpacity(0.1),
                                  const Color(0xFF4CAF50).withOpacity(0.2),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.restaurant_menu,
                              color: const Color(0xFF4CAF50),
                              size: 24,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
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
                      ],
                    ),
                  ),
                  // Edit icon for active donations only
                  if (isActive)
                    GestureDetector(
                      onTap: () => _editDonation(donation),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 18,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Details row
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'Posted ${_formatDateTime(donation.createdAt)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  Future<void> _editDonation(DonationModel donation) async {
    if (!mounted) return;

    // Check if there are any pending requests for this donation
    final matchingProvider = context.read<MatchingProvider>();
    final auth = context.read<AuthProvider>();

    if (auth.user == null) return;

    // Load matches to check for pending requests
    await matchingProvider.loadDonorMatches(auth.user!.uid);

    final pendingMatches = matchingProvider.donorMatches
        .where(
          (match) =>
              match.donationId == donation.id && match.status == 'pending',
        )
        .toList();

    if (pendingMatches.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot edit donation with pending requests'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // Create controllers with current values
    final foodNameController = TextEditingController(text: donation.foodName);
    final descriptionController = TextEditingController(
      text: donation.description,
    );
    final quantityController = TextEditingController(
      text: donation.quantity.toString(),
    );
    final quantityTypeController = TextEditingController(
      text: donation.quantityType,
    );
    final locationController = TextEditingController(
      text: donation.pickupLocation,
    );
    final notesController = TextEditingController(
      text: donation.additionalNotes ?? '',
    );

    DateTime selectedExpiryDate = donation.expiryDate;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => LayoutBuilder(
          builder: (context, constraints) {
            final isWideScreen = constraints.maxWidth > 600;

            return AlertDialog(
              title: const Text('Edit Donation'),
              contentPadding: EdgeInsets.all(isWideScreen ? 24 : 16),
              content: SizedBox(
                width: isWideScreen ? 500 : double.infinity,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: foodNameController,
                        decoration: const InputDecoration(
                          labelText: 'Food Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: quantityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Quantity',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: quantityTypeController,
                              decoration: const InputDecoration(
                                labelText: 'Unit',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'Pickup Location',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Additional Notes (Optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        title: const Text('Expiry Date'),
                        subtitle: Text(
                          '${selectedExpiryDate.day}/${selectedExpiryDate.month}/${selectedExpiryDate.year}',
                        ),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedExpiryDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 30),
                            ),
                          );
                          if (date != null) {
                            setState(() {
                              selectedExpiryDate = date;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final quantity = int.tryParse(quantityController.text);
                    if (foodNameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a food name'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    if (descriptionController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a description'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    if (quantity == null || quantity <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a valid quantity'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    if (locationController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a pickup location'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    Navigator.pop(context, {
                      'foodName': foodNameController.text.trim(),
                      'description': descriptionController.text.trim(),
                      'quantity': quantity,
                      'quantityType': quantityTypeController.text.trim(),
                      'pickupLocation': locationController.text.trim(),
                      'additionalNotes': notesController.text.trim().isEmpty
                          ? null
                          : notesController.text.trim(),
                      'expiryDate': selectedExpiryDate,
                    });
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        ),
      ),
    );

    if (result != null) {
      try {
        if (!mounted) return;
        final donationProvider = context.read<DonationProvider>();
        if (!mounted) return;
        await donationProvider.updateDonation(donation.id, result);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Donation updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
          // Reload donations to show updated data
          _loadDonations();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating donation: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
