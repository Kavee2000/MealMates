import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/matching_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/match_model.dart';
import '../../config/routes.dart';
import '../../services/delivery_service.dart';
import '../../config/colors.dart';
import '../../config/enhanced_theme.dart';
import '../../l10n/app_localizations.dart';
import '../chat/chat_screen.dart';
import '../../widgets/bottom_navigation.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final int _currentIndex = 1; // Matches tab index for donors
  bool _hasLoadedOnce = false;

  @override
  void initState() {
    super.initState();

    // Defer loading until after the build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMatches();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only reload if we've loaded once before (i.e., user is returning to this screen)
    if (_hasLoadedOnce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadMatches();
        }
      });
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
        // Already on matches screen
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.myDonations);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.profile);
        break;
    }
  }

  Future<void> _loadMatches() async {
    final auth = context.read<AuthProvider>();

    if (auth.user != null) {
      try {
        // Ensure user data is loaded first
        await context.read<UserProvider>().loadUser(auth.user!.uid);

        // Load donor matches only (this screen is for donors)
        await context.read<MatchingProvider>().loadDonorMatches(auth.user!.uid);
        _hasLoadedOnce = true; // Mark that we've loaded at least once
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading matches: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _retryLoadMatches() async {
    await _loadMatches();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.read<AuthProvider>();

    if (auth.user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.matches),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body:
          Selector<
            MatchingProvider,
            ({
              bool isLoading,
              String? error,
              int matchCount,
              LoadingState state,
            })
          >(
            selector: (context, provider) => (
              isLoading: provider.isLoading,
              error: provider.error,
              matchCount: provider.donorMatches.length,
              state: provider.state,
            ),
            builder: (context, data, child) {
              return RefreshIndicator(
                onRefresh: _retryLoadMatches,
                child: data.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : data.error != null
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
                              'Error loading matches',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data.error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _retryLoadMatches,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _buildMatchesContent(context.read<MatchingProvider>()),
              );
            },
          ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: 'donor', // This screen is only for donors
      ),
    );
  }

  Widget _buildMatchesContent(MatchingProvider matchingProvider) {
    // This screen is now for donors only - showing requests from recipients
    // Recipients have their own MyRequestsScreen

    if (matchingProvider.donorMatches.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No donation requests yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'When recipients request your donations,\nthey will appear here',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: matchingProvider.donorMatches.length,
      itemBuilder: (context, index) {
        final match = matchingProvider.donorMatches[index];
        return _buildMatchCard(match);
      },
    );
  }

  Widget _buildMatchCard(MatchModel match) {
    final isPending = match.status == 'pending';
    final isAccepted = match.status == 'accepted';

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.matchDetails,
          arguments: {'matchId': match.id},
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with recipient info and status
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFF4CAF50),
                    child: Text(
                      match.recipientName[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          match.recipientName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Requested ${match.requestedQuantity} ${_getQuantityType(match.foodName)}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(match.status),
                ],
              ),
              const SizedBox(height: 16),

              // Food details
              Row(
                children: [
                  Icon(Icons.image_not_supported, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    match.foodName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Request time
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'Requested ${_formatDateTime(match.requestedAt)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),

              // Action buttons for pending requests
              if (isPending) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notifications_active,
                            size: 16,
                            color: Colors.orange[700],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'New Request - Action Required',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${match.recipientName} is requesting ${match.requestedQuantity} portions of ${match.foodName}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      if (match.notes != null && match.notes!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Message: "${match.notes}"',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _acceptMatch(match.id),
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Accept'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4CAF50),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _declineMatch(match.id),
                              icon: const Icon(Icons.close, size: 16),
                              label: const Text('Decline'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              // Additional info for accepted matches
              if (isAccepted) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pickup Details',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (match.pickupTime != null) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              match.pickupTime!,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (match.pickupLocation != null) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                match.pickupLocation!,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          const Icon(Icons.chat, size: 16, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            'Contact ${match.donorName} for pickup details',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              // Delivery method information (if arranged)
              if (match.deliveryMethod != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getDeliveryMethodIcon(
                              match.deliveryMethod,
                              match.deliveryProvider,
                            ),
                            size: 16,
                            color: _getDeliveryMethodColor(
                              match.deliveryMethod,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Delivery Method',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _getDeliveryMethodColor(
                                match.deliveryMethod,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getDeliveryMethodText(
                          match.deliveryMethod,
                          match.deliveryProvider,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (match.deliveryStatus != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 14,
                              color: _getDeliveryStatusColor(
                                match.deliveryStatus,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _getDeliveryStatusText(match.deliveryStatus),
                              style: TextStyle(
                                fontSize: 12,
                                color: _getDeliveryStatusColor(
                                  match.deliveryStatus,
                                ),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (match.deliveryArrangedAt != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Arranged ${_formatDateTime(match.deliveryArrangedAt!)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              // Action buttons for all matches
              const SizedBox(height: 16),
              _buildMatchActionButtons(match),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String text;

    switch (status) {
      case 'pending':
        color = Colors.orange;
        text = 'Pending';
        break;
      case 'accepted':
        color = Colors.green;
        text = 'Accepted';
        break;
      case 'declined':
        color = Colors.red;
        text = 'Declined';
        break;
      case 'completed':
        color = Colors.blue;
        text = 'Completed';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _getQuantityType(String foodName) {
    // This would be determined by the actual donation data
    return 'portions';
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

  Future<void> _acceptMatch(String matchId) async {
    try {
      await context.read<MatchingProvider>().acceptMatch(matchId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '✅ Request accepted successfully! Recipient will be notified.',
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );

      // Refresh the matches list to show updated status
      await _retryLoadMatches();

      // Show delivery options after accepting
      _showDeliveryOptions();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error accepting request: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _declineMatch(String matchId) async {
    try {
      await context.read<MatchingProvider>().declineMatch(matchId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Request declined. Recipient will be notified.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );

      // Refresh the matches list to show updated status
      await _retryLoadMatches();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error declining request: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showDeliveryOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arrange Delivery'),
        content: const Text(
          'Please select how you would like to arrange the delivery:',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
        ],
      ),
    );

    // Show delivery options after a short delay
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _showDeliveryOptionsDialog();
      }
    });
  }

  void _showDeliveryOptionsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Choose Delivery Method'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Option 1: Pickup by recipient
            ListTile(
              leading: const Icon(Icons.person, color: Colors.blue),
              title: const Text('Pickup by Recipient'),
              subtitle: const Text('Recipient will pick up the food'),
              onTap: () {
                Navigator.pop(context);
                _handleRecipientPickup();
              },
            ),
            const Divider(),
            // Option 2: Deliver by donor
            ListTile(
              leading: const Icon(Icons.local_shipping, color: Colors.green),
              title: const Text('Deliver by Donor'),
              subtitle: const Text('Donor will deliver the food'),
              onTap: () {
                Navigator.pop(context);
                _handleDonorDelivery();
              },
            ),
            const Divider(),
            // Option 3: Arrange delivery through app
            ListTile(
              leading: const Icon(Icons.delivery_dining, color: Colors.orange),
              title: const Text('Arrange Delivery Through App'),
              subtitle: const Text('Use Uber or PickMe delivery service'),
              onTap: () {
                Navigator.pop(context);
                _handleAppDelivery();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _handleRecipientPickup() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recipient Pickup'),
        content: const Text(
          'The recipient will arrange to pick up the food directly from you. You can use the chat feature to coordinate pickup details.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleDonorDelivery() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Donor Delivery'),
        content: const Text(
          'You will deliver the food to the recipient. You can use the chat feature to coordinate delivery details and address.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleAppDelivery() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Delivery Service'),
        content: const Text('Please select your preferred delivery service:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _openUberDelivery();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            child: const Text('Uber'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _openPickMeDelivery();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('PickMe'),
          ),
        ],
      ),
    );
  }

  void _openUberDelivery() async {
    try {
      // Mock coordinates - in real app, these would come from user location and donation location
      const double pickupLat = 6.9271;
      const double pickupLon = 79.8612;
      const double dropoffLat = 6.9271;
      const double dropoffLon = 79.8612;

      final success = await DeliveryService.openUberDelivery(
        pickupLat: pickupLat,
        pickupLon: pickupLon,
        dropoffLat: dropoffLat,
        dropoffLon: dropoffLon,
        pickupAddress: 'Pickup Location',
        dropoffAddress: 'User Address', // Would come from user profile
      );

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opening Uber...'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open Uber'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openPickMeDelivery() async {
    try {
      // Mock coordinates - in real app, these would come from user location and donation location
      const double pickupLat = 6.9271;
      const double pickupLon = 79.8612;
      const double dropoffLat = 6.9271;
      const double dropoffLon = 79.8612;

      final success = await DeliveryService.openPickMeDelivery(
        pickupLat: pickupLat,
        pickupLon: pickupLon,
        dropoffLat: dropoffLat,
        dropoffLon: dropoffLon,
        pickupAddress: 'Pickup Location',
        dropoffAddress: 'User Address', // Would come from user profile
      );

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opening PickMe...'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open PickMe'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildMatchActionButtons(MatchModel match) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: EnhancedTheme.spacingM),
      child: Row(
        children: [
          // View Donation Details
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                border: Border.all(
                  color: EnhancedTheme.primaryGreen,
                  width: 1.5,
                ),
                boxShadow: EnhancedTheme.softShadow,
              ),
              child: OutlinedButton.icon(
                onPressed: () => _viewDonationDetails(match),
                icon: const Icon(Icons.visibility, size: 18),
                label: const Text(
                  'View Donation',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: EnhancedTheme.primaryGreen,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: EnhancedTheme.spacingM),
          // Chat with Recipient - Enhanced
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: EnhancedTheme.primaryGradient,
                borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                boxShadow: EnhancedTheme.greenShadow,
              ),
              child: ElevatedButton.icon(
                onPressed: () => _chatWithRecipient(match),
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: Text(
                  'Chat with ${match.recipientName.split(' ').first}',
                  style: const TextStyle(
                    fontSize: 13,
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
          ),
        ],
      ),
    );
  }

  void _viewDonationDetails(MatchModel match) {
    Navigator.pushNamed(
      context,
      AppRoutes.donationDetails,
      arguments: {'donationId': match.donationId},
    );
  }

  Future<void> _chatWithRecipient(MatchModel match) async {
    try {
      // Create or get existing chat room
      final chatRoomId = await context.read<ChatProvider>().createChatRoom(
        match.donorId,
        match.recipientId,
        match.donationId,
      );

      if (chatRoomId != null && mounted) {
        // Navigate to chat screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              chatRoomId: chatRoomId,
              otherUserName: match.recipientName,
              otherUserId: match.recipientId,
            ),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to create chat room'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening chat: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Helper methods for delivery method display
  String _getDeliveryMethodText(String? method, String? provider) {
    if (method == null) return 'Not arranged';

    switch (method) {
      case 'pickup':
        return 'User Pickup';
      case 'donor_delivery':
        return 'Donor Delivery';
      case 'app_delivery':
        if (provider == 'uber') return 'Uber Delivery';
        if (provider == 'pickme') return 'PickMe Delivery';
        return 'App Delivery';
      default:
        return 'Unknown';
    }
  }

  IconData _getDeliveryMethodIcon(String? method, String? provider) {
    if (method == null) return Icons.help_outline;

    switch (method) {
      case 'pickup':
        return Icons.person;
      case 'donor_delivery':
        return Icons.local_shipping;
      case 'app_delivery':
        if (provider == 'uber') return Icons.delivery_dining;
        if (provider == 'pickme') return Icons.delivery_dining;
        return Icons.delivery_dining;
      default:
        return Icons.help_outline;
    }
  }

  Color _getDeliveryMethodColor(String? method) {
    if (method == null) return Colors.grey;

    switch (method) {
      case 'pickup':
        return Colors.blue;
      case 'donor_delivery':
        return Colors.green;
      case 'app_delivery':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getDeliveryStatusText(String? status) {
    if (status == null) return 'Not arranged';

    switch (status) {
      case 'pending':
        return 'Pending confirmation';
      case 'arranged':
        return 'Arranged';
      case 'in_progress':
        return 'In progress';
      case 'completed':
        return 'Completed';
      default:
        return 'Unknown status';
    }
  }

  Color _getDeliveryStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'arranged':
        return Colors.green;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
