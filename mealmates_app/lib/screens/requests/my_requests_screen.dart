import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/matching_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/donation_provider.dart';
import '../../models/match_model.dart';
import '../../config/routes.dart';
import '../../config/colors.dart';
import '../../config/enhanced_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/rating_dialog.dart';
import '../../widgets/bottom_navigation.dart';
import '../chat/chat_screen.dart';
import '../../services/database_service.dart';
import '../../services/thank_you_post_service.dart';
import '../create_thank_you_post_screen.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  int _currentIndex = 1; // My Requests tab is at index 1 for recipients

  @override
  void initState() {
    super.initState();
    // Defer loading to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRequests();
    });
  }

  Future<void> _loadRequests() async {
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      try {
        // Ensure user data is loaded first
        await context.read<UserProvider>().loadUser(auth.user!.uid);

        // Load recipient matches (their requests)
        if (mounted) {
          await context.read<MatchingProvider>().loadRecipientMatches(
            auth.user!.uid,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading requests: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        // Home - navigate to recipient dashboard
        Navigator.pushReplacementNamed(context, AppRoutes.recipientDashboard);
        break;
      case 1:
        // My Requests - already on this screen, do nothing
        break;
      case 2:
        // Find Food
        Navigator.pushNamed(context, AppRoutes.findFood).then((_) {
          // Reset to my requests when returning
          if (mounted) {
            setState(() {
              _currentIndex = 1;
            });
          }
        });
        break;
      case 3:
        // Profile
        Navigator.pushNamed(context, AppRoutes.profile).then((_) {
          // Reset to my requests when returning
          if (mounted) {
            setState(() {
              _currentIndex = 1;
            });
          }
        });
        break;
    }
  }

  void _viewDonorProfile(String donorId) {
    Navigator.pushNamed(
      context,
      '/user-profile-view',
      arguments: {'userId': donorId, 'userRole': 'donor'},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final matchingProvider = context.watch<MatchingProvider>();

    if (auth.user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myRequests),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadRequests,
        child: matchingProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : matchingProvider.error != null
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
                    const Text(
                      'Error loading requests',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      matchingProvider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadRequests,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : _buildRequestsContent(),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: 'recipient',
      ),
    );
  }

  Widget _buildRequestsContent() {
    final matchingProvider = context.watch<MatchingProvider>();

    // Show recipient requests (their own requests)
    if (matchingProvider.recipientMatches.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.list_alt, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No requests yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Your food requests will appear here\nwhen you request food from donors',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        100,
      ), // Extra bottom padding for navigation
      itemCount: matchingProvider.recipientMatches.length,
      itemBuilder: (context, index) {
        final request = matchingProvider.recipientMatches[index];
        return _buildRequestCard(request);
      },
    );
  }

  Widget _buildRequestCard(MatchModel request) {
    final isPending = request.status == 'pending';
    final isAccepted = request.status == 'accepted';
    final isDeclined = request.status == 'declined';
    final isCompleted = request.status == 'completed';

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.matchDetails,
          arguments: {'matchId': request.id},
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with donor info and status
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Text(
                      request.donorName[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Donor: ${request.donorName}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Requested ${request.requestedQuantity} ${_getQuantityType(request.foodName)}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.person, size: 20),
                        onPressed: () => _viewDonorProfile(request.donorId),
                        tooltip: 'View Donor Profile',
                      ),
                      _buildStatusChip(request.status),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Food details
              Row(
                children: [
                  Icon(Icons.image_not_supported, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    request.foodName,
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
                    'Requested ${_formatDateTime(request.requestedAt)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),

              // Show message if any
              if (request.notes != null && request.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Message:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        request.notes!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Status-specific information
              if (isPending) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.hourglass_empty,
                        size: 16,
                        color: Colors.orange[700],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Waiting for ${request.donorName} to respond',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Edit and Delete buttons for pending requests
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editRequest(request),
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: BorderSide(color: AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _deleteRequest(request),
                        icon: const Icon(Icons.delete, size: 16),
                        label: const Text('Delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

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
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: Color(0xFF4CAF50),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Request Accepted!',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4CAF50),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (request.pickupTime != null) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              request.pickupTime!,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (request.pickupLocation != null) ...[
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
                                request.pickupLocation!,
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
                            'Contact ${request.donorName} for details',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              // Delivery method information (if arranged)
              if (request.deliveryMethod != null) ...[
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
                              request.deliveryMethod,
                              request.deliveryProvider,
                            ),
                            size: 16,
                            color: _getDeliveryMethodColor(
                              request.deliveryMethod,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Delivery Method',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _getDeliveryMethodColor(
                                request.deliveryMethod,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getDeliveryMethodText(
                          request.deliveryMethod,
                          request.deliveryProvider,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (request.deliveryStatus != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 14,
                              color: _getDeliveryStatusColor(
                                request.deliveryStatus,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _getDeliveryStatusText(request.deliveryStatus),
                              style: TextStyle(
                                fontSize: 12,
                                color: _getDeliveryStatusColor(
                                  request.deliveryStatus,
                                ),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (request.deliveryArrangedAt != null) ...[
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
                              'Arranged ${_formatDateTime(request.deliveryArrangedAt!)}',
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

              if (isDeclined) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.cancel, size: 16, color: Colors.red[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Request was declined by ${request.donorName}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (isCompleted) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.done_all,
                            size: 16,
                            color: Colors.blue[700],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Request completed successfully!',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'How was your experience with ${request.donorName}?',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildRateButton(request),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildThankYouPostButton(request),
                    ],
                  ),
                ),
              ],

              // Action buttons for all requests
              const SizedBox(height: 16),
              _buildActionButtons(request),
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

  Widget _buildActionButtons(MatchModel request) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: EnhancedTheme.spacingM),
      child: Row(
        children: [
          // View Request Details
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
                onPressed: () => _viewRequestDetails(request),
                icon: const Icon(Icons.visibility, size: 18),
                label: const Text(
                  'View Details',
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
          // Chat with Donor - Enhanced
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: EnhancedTheme.primaryGradient,
                borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
                boxShadow: EnhancedTheme.greenShadow,
              ),
              child: ElevatedButton.icon(
                onPressed: () => _chatWithDonor(request),
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: Text(
                  'Chat with ${request.donorName.split(' ').first}',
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

  void _viewRequestDetails(MatchModel request) {
    Navigator.pushNamed(
      context,
      AppRoutes.matchDetails,
      arguments: {'matchId': request.id},
    );
  }

  Future<void> _chatWithDonor(MatchModel request) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Create or get existing chat room and get the actual chat room ID
      final chatRoomId = await context.read<ChatProvider>().createChatRoom(
        request.donorId,
        request.recipientId,
        request.donationId,
      );

      // Hide loading indicator
      if (mounted) {
        Navigator.pop(context);
      }

      if (chatRoomId == null) {
        throw Exception('Failed to create or find chat room');
      }

      if (!mounted) return;

      // Navigate to chat screen with the actual chat room ID
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(
            chatRoomId: chatRoomId,
            otherUserName: request.donorName,
            otherUserId: request.donorId,
          ),
        ),
      );
    } catch (e) {
      // Hide loading indicator if it's showing
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }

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

  Widget _buildRateButton(MatchModel request) {
    return SizedBox(
      height: 24,
      child: ElevatedButton(
        onPressed: () => _showRatingDialog(request),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber[600],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          minimumSize: const Size(0, 0),
          textStyle: const TextStyle(fontSize: 10),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, size: 12),
            SizedBox(width: 2),
            Text('Rate'),
          ],
        ),
      ),
    );
  }

  Widget _buildThankYouPostButton(MatchModel request) {
    return FutureBuilder<bool>(
      future: _hasThankYouPost(request.donationId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }

        final hasPost = snapshot.data ?? false;

        if (hasPost) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 12, color: Colors.green[700]),
                const SizedBox(width: 4),
                Text(
                  'Thank you post created',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.green[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return SizedBox(
          height: 24,
          child: ElevatedButton(
            onPressed: () => _createThankYouPost(request),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(0, 0),
              textStyle: const TextStyle(fontSize: 10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite, size: 12),
                SizedBox(width: 2),
                Text('Thank You'),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> _hasThankYouPost(String donationId) async {
    try {
      final auth = context.read<AuthProvider>();
      if (auth.user?.uid == null) return false;

      final posts = await ThankYouPostService.getPostsByRecipient(
        auth.user!.uid,
      );
      return posts.any((post) => post.donationId == donationId);
    } catch (e) {
      return false;
    }
  }

  Future<void> _createThankYouPost(MatchModel request) async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) return;

    try {
      // Get donation details
      final databaseService = DatabaseService();
      final donation = await databaseService.getDonation(request.donationId);
      if (donation == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Donation not found'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Get recipient user data
      final recipient = await databaseService.getUser(auth.user!.uid);
      if (recipient == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User data not found'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (mounted) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CreateThankYouPostScreen(
              donation: donation,
              recipient: recipient,
            ),
          ),
        );

        if (result == true) {
          // Refresh the request card to show the thank you post was created
          setState(() {});

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Thank you post created successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating thank you post: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showRatingDialog(MatchModel request) async {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => RatingDialog(
        userName: request.donorName,
        userRole: 'donor',
        matchId: request.id,
        onRate: (rating, comment) =>
            _rateUser(request, request.donorId, rating, comment),
      ),
    );
  }

  Future<void> _rateUser(
    MatchModel request,
    String userIdToRate,
    double rating,
    String comment,
  ) async {
    try {
      await context.read<MatchingProvider>().rateUser(
        request.id,
        request.donorId,
        request.donorName,
        request.recipientId,
        request.recipientName,
        request.donationId,
        request.foodName,
        userIdToRate,
        rating,
        comment,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error rating user: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _editRequest(MatchModel request) async {
    if (!mounted) return;

    // Get the original donation to check available quantity
    final donationProvider = context.read<DonationProvider>();
    final donation = await donationProvider.getDonation(request.donationId);

    if (donation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donation not found'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final quantityController = TextEditingController(
      text: request.requestedQuantity.toString(),
    );
    final notesController = TextEditingController(text: request.notes ?? '');

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                hintText: 'Enter quantity (max: ${donation.quantity})',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Message (Optional)',
                hintText: 'Add a message for the donor',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final quantity = int.tryParse(quantityController.text);
              if (quantity == null || quantity <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid quantity'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              if (quantity > donation.quantity) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Quantity cannot exceed available quantity (${donation.quantity})',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              Navigator.pop(context, {
                'requestedQuantity': quantity,
                'notes': notesController.text.trim().isEmpty
                    ? null
                    : notesController.text.trim(),
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      try {
        await context.read<MatchingProvider>().editMatch(request.id, result);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Request updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
          // Reload requests to show updated data
          _loadRequests();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating request: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteRequest(MatchModel request) async {
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Request'),
        content: const Text(
          'Are you sure you want to delete this request? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await context.read<MatchingProvider>().deleteMatch(request.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Request deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          // Reload requests to show updated data
          _loadRequests();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting request: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
