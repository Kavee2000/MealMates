import 'package:flutter/material.dart';
import '../../config/colors.dart';
import 'package:provider/provider.dart';
import '../../providers/matching_provider.dart';
import '../../providers/donation_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/match_model.dart';
import '../../models/donation_model.dart';
import '../../services/delivery_service.dart';
import '../chat/chat_screen.dart';
import '../create_thank_you_post_screen.dart';
import '../../widgets/bottom_navigation.dart';
import '../../services/thank_you_post_service.dart';
import '../../config/routes.dart';

class MatchDetailsScreen extends StatefulWidget {
  final String matchId;

  const MatchDetailsScreen({super.key, required this.matchId});

  @override
  State<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends State<MatchDetailsScreen> {
  MatchModel? _match;
  DonationModel? _donation;
  bool _isLoading = true;
  bool _isProcessing = false;
  final int _currentIndex = 1; // Matches tab index for donors

  @override
  void initState() {
    super.initState();
    _loadMatchDetails();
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
        Navigator.pushNamed(context, AppRoutes.myDonations);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.profile);
        break;
    }
  }

  Future<void> _loadMatchDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load real match data from database
      final match = await context.read<MatchingProvider>().getMatch(
        widget.matchId,
      );

      if (match != null) {
        setState(() {
          _match = match;
        });

        // Load associated donation details
        try {
          final donation = await context.read<DonationProvider>().getDonation(
            match.donationId,
          );
          if (donation != null) {
            setState(() {
              _donation = donation;
            });
          }
        } catch (e) {
          // Don't fail the entire screen if donation loading fails
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Match not found'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading match: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_match == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Match Details'),
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text('Match not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Details'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_match!.status == 'pending') ...[
            IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () => _declineRequest(),
            ),
            IconButton(
              icon: const Icon(Icons.check, color: Colors.green),
              onPressed: () => _acceptRequest(),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            _buildStatusBanner(),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipient Info
                  _buildRecipientSection(),
                  const SizedBox(height: 16),

                  // Request Details
                  _buildRequestDetailsSection(),
                  const SizedBox(height: 16),

                  // Donation Details (if available)
                  if (_donation != null) ...[
                    _buildDonationDetailsSection(),
                    const SizedBox(height: 16),
                  ],

                  // Message
                  if (_match!.notes != null) ...[
                    _buildMessageSection(),
                    const SizedBox(height: 16),
                  ],

                  // Action Buttons
                  if (_match!.status == 'pending') ...[
                    _buildActionButtons(),
                    const SizedBox(height: 16),
                  ] else if (_match!.status == 'accepted') ...[
                    _buildAcceptedActions(),
                    const SizedBox(height: 16),
                  ] else if (_match!.status == 'completed') ...[
                    _buildCompletedActions(),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: 'donor', // This screen is only for donors
      ),
    );
  }

  Widget _buildStatusBanner() {
    Color backgroundColor;
    Color textColor;
    String statusText;

    switch (_match!.status) {
      case 'pending':
        backgroundColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange;
        statusText = 'Pending Review';
        break;
      case 'accepted':
        backgroundColor = Colors.green.withOpacity(0.1);
        textColor = Colors.green;
        statusText = 'Request Accepted';
        break;
      case 'declined':
        backgroundColor = Colors.red.withOpacity(0.1);
        textColor = Colors.red;
        statusText = 'Request Declined';
        break;
      case 'completed':
        backgroundColor = Colors.blue.withOpacity(0.1);
        textColor = Colors.blue;
        statusText = 'Completed';
        break;
      default:
        backgroundColor = Colors.grey.withOpacity(0.1);
        textColor = Colors.grey;
        statusText = 'Unknown';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(bottom: BorderSide(color: textColor.withOpacity(0.3))),
      ),
      child: Row(
        children: [
          Icon(_getStatusIcon(_match!.status), color: textColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  _getStatusDescription(_match!.status),
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipientSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF4CAF50),
              child: Text(
                _match!.recipientName[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _match!.recipientName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Food Recipient',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () => _viewRecipientProfile(),
            ),
            IconButton(
              icon: const Icon(Icons.message),
              onPressed: () => _openChat(),
            ),
            IconButton(
              icon: const Icon(Icons.phone),
              onPressed: () => _callRecipient(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Request Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.image_not_supported,
                    label: 'Food Item',
                    value: _match!.foodName,
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.shopping_cart,
                    label: 'Quantity',
                    value: '${_match!.requestedQuantity}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.access_time,
                    label: 'Requested',
                    value: _formatTimeAgo(_match!.requestedAt),
                  ),
                ),
                if (_match!.respondedAt != null)
                  Expanded(
                    child: _buildDetailItem(
                      icon: Icons.schedule,
                      label: 'Responded',
                      value: _formatTimeAgo(_match!.respondedAt!),
                    ),
                  ),
              ],
            ),
            if (_match!.pickupLocation != null) ...[
              const SizedBox(height: 16),
              _buildDetailItem(
                icon: Icons.location_on,
                label: 'Pickup Location',
                value: _match!.pickupLocation!,
              ),
            ],
            if (_match!.pickupTime != null) ...[
              const SizedBox(height: 16),
              _buildDetailItem(
                icon: Icons.access_time_filled,
                label: 'Pickup Time',
                value: _match!.pickupTime!,
              ),
            ],
            if (_match!.completedAt != null) ...[
              const SizedBox(height: 16),
              _buildDetailItem(
                icon: Icons.check_circle,
                label: 'Completed',
                value: _formatTimeAgo(_match!.completedAt!),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Match ID: ${_match!.id}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.inventory, color: Color(0xFF4CAF50)),
                const SizedBox(width: 8),
                const Text(
                  'Original Donation Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.image_not_supported,
                    label: 'Food Name',
                    value: _donation!.foodName,
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.shopping_cart,
                    label: 'Total Quantity',
                    value: '${_donation!.quantity} ${_donation!.quantityType}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.description,
                    label: 'Description',
                    value: _donation!.description,
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.location_on,
                    label: 'Pickup Location',
                    value: _donation!.pickupLocation,
                  ),
                ),
              ],
            ),
            if (_donation!.additionalNotes != null &&
                _donation!.additionalNotes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildDetailItem(
                icon: Icons.note,
                label: 'Additional Notes',
                value: _donation!.additionalNotes!,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.calendar_today,
                    label: 'Expiry Date',
                    value: _formatDate(_donation!.expiryDate),
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.access_time,
                    label: 'Created',
                    value: _formatTimeAgo(_donation!.createdAt),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Message from ${_match!.recipientName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_match!.notes != null && _match!.notes!.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _match!.notes!,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.message_outlined,
                      color: Colors.grey[500],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'No message provided',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isProcessing ? null : _acceptRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isProcessing
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    'Accept Request',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: _isProcessing ? null : _declineRequest,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.red),
            ),
            child: const Text(
              'Decline',
              style: TextStyle(fontSize: 16, color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAcceptedActions() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _markAsCompleted(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Mark as Completed',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => _openChat(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Color(0xFF4CAF50)),
            ),
            child: Text(
              'Chat with ${_match!.recipientName}',
              style: const TextStyle(fontSize: 16, color: Color(0xFF4CAF50)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedActions() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green[200]!),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[600], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Donation completed successfully!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FutureBuilder<bool>(
                future: _hasThankYouPost(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox.shrink();
                  }

                  final hasPost = snapshot.data ?? false;

                  if (hasPost) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite,
                            size: 16,
                            color: Colors.green[700],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Thank you post received!',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.green[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openChat(),
                      icon: const Icon(Icons.chat, size: 18),
                      label: const Text('Chat with Recipient'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<bool> _hasThankYouPost() async {
    try {
      final posts = await ThankYouPostService.getPostsByRecipient(
        _match!.recipientId,
      );
      return posts.any((post) => post.donationId == _match!.donationId);
    } catch (e) {
      return false;
    }
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'accepted':
        return Icons.check_circle;
      case 'declined':
        return Icons.cancel;
      case 'completed':
        return Icons.done_all;
      default:
        return Icons.help;
    }
  }

  String _getStatusDescription(String status) {
    switch (status) {
      case 'pending':
        return 'Waiting for your response';
      case 'accepted':
        return 'Arrange pickup with recipient';
      case 'declined':
        return 'Request has been declined';
      case 'completed':
        return 'Donation has been completed';
      default:
        return 'Unknown status';
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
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

  String _formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  Future<void> _acceptRequest() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      await context.read<MatchingProvider>().acceptMatch(_match!.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request accepted!'),
            backgroundColor: Colors.green,
          ),
        );

        // Show delivery options after accepting
        _showDeliveryOptions();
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
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _declineRequest() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Decline Request'),
        content: const Text('Are you sure you want to decline this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Decline'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await context.read<MatchingProvider>().declineMatch(_match!.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request declined'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.pop(context);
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
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _markAsCompleted() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Completed'),
        content: const Text(
          'Are you sure you want to mark this donation as completed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Complete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await context.read<MatchingProvider>().completeMatch(_match!.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Donation marked as completed!'),
            backgroundColor: Colors.green,
          ),
        );

        // Show feedback option
        _showFeedbackOption();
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

  void _showFeedbackOption() {
    final auth = context.read<AuthProvider>();
    final isRecipient = auth.userRole == 'recipient';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isRecipient ? 'Thank You!' : 'Rate Your Experience'),
        content: Text(
          isRecipient
              ? 'Would you like to create a thank you post for the donor?'
              : 'Would you like to rate this donation experience?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          if (isRecipient) ...[
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _navigateToThankYouPost();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Create Thank You Post'),
            ),
          ] else ...[
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _navigateToFeedback();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Rate Now'),
            ),
          ],
        ],
      ),
    );
  }

  void _navigateToFeedback() {
    Navigator.pushNamed(
      context,
      '/feedback',
      arguments: {'match': _match, 'feedbackType': 'donor_to_recipient'},
    );
  }

  void _navigateToThankYouPost() async {
    if (_match == null) return;

    // Get donation details
    final donation = await context.read<DonationProvider>().getDonation(
      _match!.donationId,
    );
    if (donation == null) return;

    // Get recipient details
    final user = context.read<UserProvider>().user;
    if (user == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CreateThankYouPostScreen(donation: donation, recipient: user),
      ),
    );

    // If thank you post was created successfully, show success message
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you post created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _openChat() async {
    try {
      final chatProvider = context.read<ChatProvider>();

      // Create or get existing chat room with initial message
      final chatRoomId = await chatProvider.createChatRoom(
        _match!.donorId,
        _match!.recipientId,
        _match!.donationId,
        initialMessage:
            _match!.notes ?? 'I would like to request this food donation.',
        recipientName: _match!.recipientName,
      );

      if (chatRoomId != null && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              chatRoomId: chatRoomId,
              otherUserName: _match!.recipientName,
              otherUserId: _match!.recipientId,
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

  void _callRecipient() {
    // TODO: Implement phone call
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Initiating call...')));
  }

  void _viewRecipientProfile() {
    if (_match?.recipientId != null) {
      Navigator.pushNamed(
        context,
        '/user-profile-view',
        arguments: {'userId': _match!.recipientId, 'userRole': 'recipient'},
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
              title: Text('Pickup by ${_match!.recipientName}'),
              subtitle: const Text('User will pick up the food'),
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
        title: const Text('User Pickup'),
        content: const Text(
          'The user will arrange to pick up the food directly from you. You can use the chat feature to coordinate pickup details.',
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
          'You will deliver the food to the user. You can use the chat feature to coordinate delivery details and address.',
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
        pickupAddress: _match?.pickupLocation ?? 'Pickup Location',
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
        pickupAddress: _match?.pickupLocation ?? 'Pickup Location',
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
}
