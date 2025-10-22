import 'package:flutter/material.dart';
import 'package:mealmates_app/config/colors.dart';
import 'package:mealmates_app/providers/user_provider.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donation_provider.dart';
import '../../providers/matching_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/donation_model.dart';
import '../../models/match_model.dart';
import '../chat/chat_screen.dart';
import '../../services/delivery_service.dart';
import '../../services/social_sharing_service.dart';
import '../../services/openstreetmap_service.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/osm_donations_map_widget.dart';
import '../../config/routes.dart';
import 'package:latlong2/latlong.dart';

class DonationDetailsScreen extends StatefulWidget {
  final String donationId;

  const DonationDetailsScreen({super.key, required this.donationId});

  @override
  State<DonationDetailsScreen> createState() => _DonationDetailsScreenState();
}

class _DonationDetailsScreenState extends State<DonationDetailsScreen> {
  DonationModel? _donation;
  bool _isLoading = true;
  bool _isRequesting = false;
  final _quantityController = TextEditingController();
  final _messageController = TextEditingController();
  final int _currentIndex = 2; // Default to find food tab for recipients

  @override
  void initState() {
    super.initState();
    _loadDonationDetails();
  }

  void _onTabTapped(int index) {
    final auth = context.read<AuthProvider>();
    final userRole = auth.userRole ?? 'recipient';

    switch (index) {
      case 0:
        final route = userRole == 'donor'
            ? AppRoutes.donorDashboard
            : AppRoutes.recipientDashboard;
        Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);
        break;
      case 1:
        if (userRole == 'donor') {
          Navigator.pushNamed(context, AppRoutes.matches);
        } else {
          Navigator.pushNamed(context, AppRoutes.myRequests);
        }
        break;
      case 2:
        if (userRole == 'donor') {
          Navigator.pushNamed(context, AppRoutes.myDonations);
        } else {
          Navigator.pushNamed(context, AppRoutes.findFood);
        }
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.profile);
        break;
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadDonationDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load real donation data from database
      final donation = await context.read<DonationProvider>().getDonation(
        widget.donationId,
      );

      if (donation != null) {
        setState(() {
          _donation = donation;
          _quantityController.text = '1';
        });

        // Load matches to get delivery method info
        if (!mounted) return;
        final auth = context.read<AuthProvider>();
        if (auth.user != null) {
          try {
            if (auth.userRole == 'donor') {
              if (!mounted) return;
              await context.read<MatchingProvider>().loadDonorMatches(
                auth.user!.uid,
              );
            } else {
              if (!mounted) return;
              await context.read<MatchingProvider>().loadRecipientMatches(
                auth.user!.uid,
              );
            }
          } catch (e) {
            // Don't fail the entire screen if match loading fails
            // Error loading matches
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Donation not found'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading donation: ${e.toString()}'),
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

    if (_donation == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Donation Details'),
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text('Donation not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation Details'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => _openDirections(),
            tooltip: 'View on Map',
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareDonation(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            _buildImageSection(),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Status
                  _buildHeaderSection(),
                  const SizedBox(height: 16),

                  // Donor Info
                  _buildDonorSection(),
                  const SizedBox(height: 16),

                  // Food Details
                  _buildFoodDetailsSection(),
                  const SizedBox(height: 16),

                  // Location
                  _buildLocationSection(),
                  const SizedBox(height: 16),

                  // Delivery Method (if match exists)
                  _buildDeliveryMethodSection(),
                  const SizedBox(height: 16),

                  // Additional Notes
                  if (_donation!.additionalNotes != null) ...[
                    _buildNotesSection(),
                    const SizedBox(height: 16),
                  ],

                  // Action Buttons
                  if (_donation!.status == 'available' &&
                      !_isDonorViewingOwnDonation()) ...[
                    _buildActionButtons(),
                    const SizedBox(height: 16),
                  ] else if (_isDonorViewingOwnDonation()) ...[
                    // Show delete button for donors even if donation is not available
                    _buildDonorActionButtons(),
                    const SizedBox(height: 16),
                  ] else ...[
                    // Show message if donation is not available
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _getStatusColor(
                          _donation!.status,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _getStatusColor(
                            _donation!.status,
                          ).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _getStatusIcon(_donation!.status),
                            size: 20,
                            color: _getStatusColor(_donation!.status),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _getStatusMessage(_donation!.status),
                              style: TextStyle(
                                fontSize: 14,
                                color: _getStatusColor(_donation!.status),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
        userRole: context.read<AuthProvider>().userRole ?? 'recipient',
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: _donation!.imageUrl != null && _donation!.imageUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                _donation!.imageUrl!,
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey,
                      size: 64,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: double.infinity,
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
            )
          : Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.image_not_supported,
                color: Colors.grey,
                size: 64,
              ),
            ),
    );
  }

  Widget _buildHeaderSection() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _donation!.foodName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_donation!.quantity} ${_donation!.quantityType}',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(_donation!.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _getStatusColor(_donation!.status)),
          ),
          child: Text(
            _donation!.status.toUpperCase(),
            style: TextStyle(
              color: _getStatusColor(_donation!.status),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDonorSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF4CAF50),
              child: Text(
                _donation!.donorName[0].toUpperCase(),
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
                    _donation!.donorName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Food Donor',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () => _viewDonorProfile(),
            ),
            IconButton(
              icon: const Icon(Icons.message),
              onPressed: () => _contactDonor(),
            ),
            IconButton(
              icon: const Icon(Icons.phone),
              onPressed: () => _callDonor(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Food Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _donation!.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildDetailItem(
                  icon: Icons.schedule,
                  label: 'Expires',
                  value: _formatExpiryDate(_donation!.expiryDate),
                ),
                const SizedBox(width: 24),
                _buildDetailItem(
                  icon: Icons.access_time,
                  label: 'Posted',
                  value: _formatTimeAgo(_donation!.createdAt),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Color(0xFF4CAF50)),
                const SizedBox(width: 8),
                const Text(
                  'Pickup Location',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.map, color: Color(0xFF4CAF50)),
                  onPressed: () => _openDirections(),
                  tooltip: 'View on Map',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _donation!.pickupLocation,
              style: const TextStyle(fontSize: 16),
            ),
            if (_donation!.latitude != null &&
                _donation!.longitude != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.my_location,
                    size: 16,
                    color: Color(0xFF757575),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Coordinates: ${_donation!.latitude!.toStringAsFixed(4)}, ${_donation!.longitude!.toStringAsFixed(4)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openDirections(),
                icon: const Icon(Icons.map, color: Colors.white),
                label: const Text(
                  'View on Map',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryMethodSection() {
    // Get current delivery method from match data
    final auth = context.read<AuthProvider>();
    final matchingProvider = context.read<MatchingProvider>();

    MatchModel? currentMatch;
    try {
      final userMatches = auth.userRole == 'donor'
          ? matchingProvider.donorMatches
          : matchingProvider.recipientMatches;

      try {
        currentMatch = userMatches.firstWhere(
          (m) => m.donationId == _donation!.id,
        );
      } catch (e) {
        currentMatch = null;
      }
    } catch (e) {
      // No match found yet
    }

    final deliveryMethod = currentMatch?.deliveryMethod;
    final deliveryProvider = currentMatch?.deliveryProvider;
    final deliveryStatus = currentMatch?.deliveryStatus;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Delivery Method',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () => _showDeliveryOptionsDialog(),
                  tooltip: 'Update Delivery Method',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  _getDeliveryMethodIcon(deliveryMethod, deliveryProvider),
                  color: _getDeliveryMethodColor(deliveryMethod),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getDeliveryMethodText(deliveryMethod, deliveryProvider),
                    style: TextStyle(
                      fontSize: 16,
                      color: deliveryMethod != null
                          ? Colors.black87
                          : Colors.grey[600],
                      fontWeight: deliveryMethod != null
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (deliveryMethod == null)
                  TextButton(
                    onPressed: () => _showDeliveryOptionsDialog(),
                    child: const Text('Arrange Now'),
                  )
                else
                  TextButton(
                    onPressed: () => _showDeliveryOptionsDialog(),
                    child: const Text('Change'),
                  ),
              ],
            ),
            if (deliveryMethod != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: _getDeliveryStatusColor(deliveryStatus),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getDeliveryStatusText(deliveryStatus),
                    style: TextStyle(
                      fontSize: 14,
                      color: _getDeliveryStatusColor(deliveryStatus),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: deliveryMethod != null
                    ? Colors.green.withOpacity(0.1)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: deliveryMethod != null
                      ? Colors.green.withOpacity(0.3)
                      : Colors.blue.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    deliveryMethod != null ? Icons.info : Icons.info_outline,
                    size: 16,
                    color: deliveryMethod != null
                        ? Colors.green[700]
                        : Colors.blue[700],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      deliveryMethod != null
                          ? 'Delivery method has been arranged. Both parties have been notified.'
                          : 'Discuss delivery method with the other party and update it here.',
                      style: TextStyle(
                        fontSize: 12,
                        color: deliveryMethod != null
                            ? Colors.green[700]
                            : Colors.blue[700],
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

  Widget _buildNotesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Additional Notes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _donation!.additionalNotes!,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Main Request Button
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4CAF50), Color(0xFF388E3C)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4CAF50).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isRequesting ? null : _showRequestDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: _isRequesting
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Sending Request...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Request This Food',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),

        // Contact Button (dynamic based on user role)
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _contactDonor(),
            icon: const Icon(Icons.chat),
            label: Text(_getContactButtonText()),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Color(0xFF4CAF50), width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Share Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _shareDonation(),
            icon: const Icon(Icons.share),
            label: const Text('Share This Donation'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Color(0xFF2196F3), width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Delete Button (only for donors viewing their own donations)
        if (_isDonorViewingOwnDonation()) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showDeleteConfirmation(),
              icon: const Icon(Icons.delete, color: Colors.grey),
              label: const Text(
                'Delete This Donation',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Colors.grey, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],

        // Info text
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tap "Request This Food" to send a request to the donor. They will be notified and can accept or decline your request.',
                  style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDonorActionButtons() {
    return Column(
      children: [
        // Delete Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _showDeleteConfirmation(),
            icon: const Icon(Icons.delete, color: Colors.white),
            label: const Text(
              'Delete This Donation',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Contact Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _contactDonor(),
            icon: const Icon(Icons.chat),
            label: const Text('Contact Recipients'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Color(0xFF4CAF50), width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Share Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _shareDonation(),
            icon: const Icon(Icons.share),
            label: const Text('Share This Donation'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Color(0xFF2196F3), width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Info text
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _getStatusColor(_donation!.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _getStatusColor(_donation!.status).withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _getStatusIcon(_donation!.status),
                size: 16,
                color: _getStatusColor(_donation!.status),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _getDonorStatusMessage(_donation!.status),
                  style: TextStyle(
                    fontSize: 12,
                    color: _getStatusColor(_donation!.status),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      case 'expired':
        return Colors.red;
      case 'reserved':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'available':
        return Icons.check_circle;
      case 'pending':
        return Icons.schedule;
      case 'completed':
        return Icons.done_all;
      case 'expired':
        return Icons.access_time;
      case 'reserved':
        return Icons.bookmark;
      default:
        return Icons.info_outline;
    }
  }

  String _getStatusMessage(String status) {
    switch (status) {
      case 'available':
        return 'This donation is available for requests.';
      case 'pending':
        return 'This donation has pending requests.';
      case 'completed':
        return 'This donation has been successfully completed.';
      case 'expired':
        return 'This donation has expired and is no longer available.';
      case 'reserved':
        return 'This donation has been reserved by someone.';
      default:
        return 'This donation status is $status.';
    }
  }

  String _getDonorStatusMessage(String status) {
    switch (status) {
      case 'available':
        return 'This donation is available for requests. You can delete it or wait for requests.';
      case 'pending':
        return 'This donation has pending requests. You can contact recipients to coordinate pickup.';
      case 'completed':
        return 'This donation has been successfully completed. You can delete it from your records.';
      case 'expired':
        return 'This donation has expired. You can delete it or contact recipients to coordinate pickup.';
      case 'reserved':
        return 'This donation has been reserved. You can contact the recipient to coordinate pickup.';
      default:
        return 'This donation status is $status. You can delete it or contact recipients.';
    }
  }

  String _formatExpiryDate(DateTime expiryDate) {
    final now = DateTime.now();
    final difference = expiryDate.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays} days';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes';
    } else {
      return 'Expired';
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

  void _showRequestDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Donation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                hintText: 'How many do you need?',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Message (Optional)',
                hintText: 'Add a message for the donor...',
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
              Navigator.pop(context);
              _requestDonation();
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  Future<void> _requestDonation() async {
    if (_donation == null) return;

    setState(() {
      _isRequesting = true;
    });

    try {
      final auth = context.read<AuthProvider>();
      if (auth.user == null) throw Exception('User not authenticated');

      final quantity = int.tryParse(_quantityController.text) ?? 1;
      if (quantity > _donation!.quantity) {
        throw Exception('Requested quantity exceeds available quantity');
      }

      if (!mounted) return;
      final match = MatchModel(
        id: '',
        donationId: _donation!.id,
        donorId: _donation!.donorId,
        donorName: _donation!.donorName,
        recipientId: auth.user!.uid,
        recipientName: context.read<UserProvider>().user?.name ?? 'User',
        foodName: _donation!.foodName,
        requestedQuantity: quantity,
        status: 'pending',
        requestedAt: DateTime.now(),
        notes: _messageController.text.trim().isEmpty
            ? null
            : _messageController.text.trim(),
      );

      if (!mounted) return;
      final matchId = await context.read<MatchingProvider>().createMatch(match);

      if (matchId != null) {
        // Create chat room
        if (!mounted) return;
        await context.read<ChatProvider>().createChatRoom(
          _donation!.donorId,
          auth.user!.uid,
          _donation!.id,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✅ Request sent successfully! ${_donation!.donorName} will be notified.',
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );

          // Show delivery options
          _showDeliveryOptions();
        }
      } else {
        if (!mounted) return;
        final matchingProvider = context.read<MatchingProvider>();
        final errorMessage = matchingProvider.error ?? 'Unknown error occurred';
        throw Exception('Failed to create match: $errorMessage');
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
          _isRequesting = false;
        });
      }
    }
  }

  void _contactDonor() {
    final auth = context.read<AuthProvider>();
    final currentUserId = auth.user?.uid;
    final userRole = auth.userRole;

    // Determine who we're contacting
    String contactPersonName;
    if (currentUserId == _donation?.donorId) {
      contactPersonName = 'Recipients';
    } else if (userRole == 'recipient') {
      contactPersonName = _donation?.donorName ?? 'Donor';
    } else {
      contactPersonName = _donation?.donorName ?? 'Donor';
    }

    // Navigate to chat or show contact options
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Send Message'),
              onTap: () {
                Navigator.pop(context);
                _openChat();
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: Text('Call $contactPersonName'),
              onTap: () {
                Navigator.pop(context);
                _callDonor();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openChat() async {
    try {
      final auth = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();
      final currentUserId = auth.user!.uid;
      final userRole = auth.userRole;

      String chatRoomId;
      String otherUserName;
      String otherUserId;

      if (userRole == 'donor') {
        // Donor is viewing their own donation, they want to chat with recipients
        // Get the first recipient who has requested this donation
        final matchingProvider = context.read<MatchingProvider>();
        final donorMatches = matchingProvider.donorMatches;

        // Find a match for this donation
        try {
          final match = donorMatches.firstWhere(
            (m) => m.donationId == _donation!.id,
          );

          chatRoomId =
              await chatProvider.createChatRoom(
                _donation!.donorId,
                match.recipientId,
                _donation!.id,
              ) ??
              '';

          otherUserName = match.recipientName;
          otherUserId = match.recipientId;
        } catch (e) {
          // No matches found, show error message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No recipients have requested this donation yet'),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
      } else {
        // Recipient wants to chat with the donor
        chatRoomId =
            await chatProvider.createChatRoom(
              _donation!.donorId,
              currentUserId,
              _donation!.id,
            ) ??
            '';

        otherUserName = _donation!.donorName;
        otherUserId = _donation!.donorId;
      }

      if (chatRoomId.isNotEmpty && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              chatRoomId: chatRoomId,
              otherUserName: otherUserName,
              otherUserId: otherUserId,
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

  void _callDonor() {
    // TODO: Implement phone call
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Initiating call...')));
  }

  void _viewDonorProfile() {
    if (_donation?.donorId != null) {
      Navigator.pushNamed(
        context,
        '/user-profile-view',
        arguments: {'userId': _donation!.donorId, 'userRole': 'donor'},
      );
    }
  }

  Future<void> _openDirections() async {
    if (_donation == null) return;

    try {
      // Check if donation has coordinates
      if (_donation!.latitude != null && _donation!.longitude != null) {
        // Open the donations map widget centered on this donation
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OSMDonationsMapWidget(
              title: 'Donation Location',
              initialCenter: LatLng(
                _donation!.latitude!,
                _donation!.longitude!,
              ),
              onDonationSelected: (donation) {
                // If user taps on a different donation, navigate to its details
                Navigator.pushNamed(
                  context,
                  AppRoutes.donationDetails,
                  arguments: {'donationId': donation.id},
                );
              },
            ),
          ),
        );
      } else {
        // If no coordinates, try to geocode the pickup location
        if (_donation!.pickupLocation.isNotEmpty) {
          try {
            final coordinates = await OpenStreetMapService.geocodeAddress(
              _donation!.pickupLocation,
            );
            if (coordinates != null) {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OSMDonationsMapWidget(
                    title: 'Donation Location',
                    initialCenter: coordinates,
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
            } else {
              _showLocationError('Could not find location on map');
            }
          } catch (e) {
            _showLocationError('Error loading location: ${e.toString()}');
          }
        } else {
          _showLocationError('No location information available');
        }
      }
    } catch (e) {
      _showLocationError('Error opening map: ${e.toString()}');
    }
  }

  void _showLocationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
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
              title: const Text('Pickup by User'),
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
              title: Text('Deliver by ${_donation!.donorName}'),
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

  void _handleRecipientPickup() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delivery Method'),
        content: const Text(
          'The user will arrange to pick up the food directly from you. You can use the chat feature to coordinate pickup details.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Update the match with pickup delivery method
      await _updateDeliveryMethod('pickup', 'manual', 'arranged');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Delivery method updated to User Pickup'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _handleDonorDelivery() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delivery Method'),
        content: const Text(
          'You will deliver the food to the user. You can use the chat feature to coordinate delivery details and address.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Update the match with donor delivery method
      await _updateDeliveryMethod('donor_delivery', 'manual', 'arranged');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Delivery method updated to Donor Delivery'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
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
        pickupAddress: _donation!.pickupLocation,
        dropoffAddress: 'User Address', // Would come from user profile
      );

      if (success) {
        // Update the match with Uber delivery method
        await _updateDeliveryMethod('app_delivery', 'uber', 'arranged');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Delivery method updated to Uber Delivery'),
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
        pickupAddress: _donation!.pickupLocation,
        dropoffAddress: 'User Address', // Would come from user profile
      );

      if (success) {
        // Update the match with PickMe delivery method
        await _updateDeliveryMethod('app_delivery', 'pickme', 'arranged');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Delivery method updated to PickMe Delivery'),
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

  void _shareDonation() async {
    if (_donation == null) return;

    try {
      await SocialSharingService.shareDonation(_donation!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Donation shared successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing donation: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getContactButtonText() {
    final auth = context.read<AuthProvider>();
    final currentUserId = auth.user?.uid;
    final userRole = auth.userRole;

    // If current user is the donor, show "Contact Recipients"
    if (currentUserId == _donation?.donorId) {
      return 'Contact Recipients';
    }

    // If current user is a recipient, show "Contact [Donor Name]"
    if (userRole == 'recipient') {
      return 'Contact ${_donation?.donorName ?? 'Donor'}';
    }

    // Default fallback
    return 'Contact ${_donation?.donorName ?? 'Donor'}';
  }

  // Update delivery method in the database
  Future<void> _updateDeliveryMethod(
    String method,
    String provider,
    String status,
  ) async {
    try {
      final auth = context.read<AuthProvider>();
      if (auth.user == null) return;

      // Find the match for this donation and current user
      if (!mounted) return;
      final matchingProvider = context.read<MatchingProvider>();

      // Get all matches for the current user
      final userMatches = auth.userRole == 'donor'
          ? matchingProvider.donorMatches
          : matchingProvider.recipientMatches;

      // Find the match for this donation
      final match = userMatches.firstWhere(
        (m) => m.donationId == _donation!.id,
        orElse: () => throw Exception('No match found for this donation'),
      );

      // Update delivery method in the match
      await matchingProvider.updateMatchWithDelivery(match.id, {
        'deliveryMethod': method,
        'deliveryProvider': provider,
        'deliveryStatus': status,
        'deliveryArrangedAt': DateTime.now(),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating delivery method: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Get delivery method display text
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

  // Get delivery method icon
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

  // Get delivery method color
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

  // Get delivery status text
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

  // Get delivery status color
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

  // Check if current user is a donor viewing their own donation
  bool _isDonorViewingOwnDonation() {
    final auth = context.read<AuthProvider>();
    return auth.user != null &&
        auth.userRole == 'donor' &&
        _donation != null &&
        auth.user!.uid == _donation!.donorId;
  }

  // Show delete confirmation dialog
  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Donation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you sure you want to delete this donation?',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This action cannot be undone. The donation will be permanently removed.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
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
              Navigator.pop(context);
              _deleteDonation();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Delete the donation
  Future<void> _deleteDonation() async {
    if (_donation == null) return;

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Delete the donation
      if (!mounted) return;
      await context.read<DonationProvider>().deleteDonation(_donation!.id);

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Donation deleted successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Navigate back to previous screen
        Navigator.pop(context);
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting donation: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
