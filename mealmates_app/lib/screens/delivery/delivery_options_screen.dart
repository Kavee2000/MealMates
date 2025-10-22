import 'package:flutter/material.dart';
import '../../models/match_model.dart';
import '../../services/delivery_service.dart';
import '../../config/colors.dart';

class DeliveryOptionsScreen extends StatefulWidget {
  final String matchId;

  const DeliveryOptionsScreen({super.key, required this.matchId});

  @override
  State<DeliveryOptionsScreen> createState() => _DeliveryOptionsScreenState();
}

class _DeliveryOptionsScreenState extends State<DeliveryOptionsScreen> {
  bool _isLoading = false;
  Map<String, bool> _appAvailability = {};
  Map<String, Map<String, dynamic>?> _deliveryEstimates = {};
  MatchModel? _match;

  @override
  void initState() {
    super.initState();
    _loadMatchAndDeliveryOptions();
  }

  Future<void> _loadMatchAndDeliveryOptions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load match data
      // TODO: Implement match loading from DatabaseService
      // _match = await DatabaseService().getMatch(widget.matchId);

      await _loadDeliveryOptions();
    } catch (e) {
      // Error loading match
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadDeliveryOptions() async {
    try {
      // Check app availability
      _appAvailability = await DeliveryService.checkDeliveryAppAvailability();

      // Get delivery estimates if match data is available
      if (_match != null) {
        // Use placeholder coordinates for now - in a real app, these would come from the donation location
        const double pickupLat = 6.9271; // Colombo coordinates as placeholder
        const double pickupLon = 79.8612;
        const double dropoffLat = 6.9271; // Same as pickup for now
        const double dropoffLon = 79.8612;

        if (_appAvailability['uber'] == true) {
          _deliveryEstimates['uber'] =
              await DeliveryService.getDeliveryEstimate(
                pickupLat: pickupLat,
                pickupLon: pickupLon,
                dropoffLat: dropoffLat,
                dropoffLon: dropoffLon,
                provider: 'uber',
              );
        }

        if (_appAvailability['pickme'] == true) {
          _deliveryEstimates['pickme'] =
              await DeliveryService.getDeliveryEstimate(
                pickupLat: pickupLat,
                pickupLon: pickupLon,
                dropoffLat: dropoffLat,
                dropoffLon: dropoffLon,
                provider: 'pickme',
              );
        }
      }
    } catch (e) {
      // Error loading delivery options
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Options'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _match == null
          ? const Center(child: Text('Match not found'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Match Info
                  _buildMatchInfoCard(),
                  const SizedBox(height: 24),

                  // Delivery Options
                  _buildDeliveryOptionsSection(),
                  const SizedBox(height: 24),

                  // Manual Pickup Option
                  _buildManualPickupOption(),
                ],
              ),
            ),
    );
  }

  Widget _buildMatchInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.local_shipping, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _match?.foodName ?? 'Loading...',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_match?.requestedQuantity ?? 0} portions',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildLocationInfo(
              'Pickup',
              _match?.pickupLocation ?? 'Loading...',
              Icons.location_on,
            ),
            const SizedBox(height: 8),
            _buildLocationInfo(
              'Pickup Time',
              _match?.pickupTime ?? 'To be arranged',
              Icons.access_time,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInfo(String title, String address, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              Text(
                address,
                style: const TextStyle(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryOptionsSection() {
    final availableProviders = _appAvailability.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    if (availableProviders.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text(
                'No Delivery Apps Available',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Please arrange manual pickup or install Uber/PickMe apps.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose Delivery Service',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...availableProviders.map((provider) => _buildDeliveryOption(provider)),
      ],
    );
  }

  Widget _buildDeliveryOption(String provider) {
    final estimate = _deliveryEstimates[provider];
    final isUber = provider == 'uber';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _selectDeliveryOption(provider),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Provider Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isUber ? Colors.black : AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isUber ? Icons.local_taxi : Icons.motorcycle,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),

              // Provider Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUber ? 'Uber Delivery' : 'PickMe Delivery',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (estimate != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        estimate['estimatedTime'] ?? '15-25 min',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        estimate['estimatedCost'] ?? '\$5.00',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Arrow
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManualPickupOption() {
    return Card(
      child: InkWell(
        onTap: () => _selectManualPickup(),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.person, color: Colors.grey[600], size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manual Pickup',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Arrange pickup directly with ${_match?.donorName ?? 'donor'}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDeliveryOption(String provider) async {
    final isUber = provider == 'uber';

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Text('Opening ${isUber ? 'Uber' : 'PickMe'}...'),
          ],
        ),
      ),
    );

    try {
      bool success;
      if (isUber) {
        // Use placeholder coordinates for now
        const double pickupLat = 6.9271;
        const double pickupLon = 79.8612;
        const double dropoffLat = 6.9271;
        const double dropoffLon = 79.8612;

        success = await DeliveryService.openUberDelivery(
          pickupLat: pickupLat,
          pickupLon: pickupLon,
          dropoffLat: dropoffLat,
          dropoffLon: dropoffLon,
          pickupAddress: _match?.pickupLocation ?? 'Pickup Location',
          dropoffAddress: 'Recipient Address',
        );
      } else {
        // Use placeholder coordinates for now
        const double pickupLat = 6.9271;
        const double pickupLon = 79.8612;
        const double dropoffLat = 6.9271;
        const double dropoffLon = 79.8612;

        success = await DeliveryService.openPickMeDelivery(
          pickupLat: pickupLat,
          pickupLon: pickupLon,
          dropoffLat: dropoffLat,
          dropoffLon: dropoffLon,
          pickupAddress: _match?.pickupLocation ?? 'Pickup Location',
          dropoffAddress: 'Recipient Address',
        );
      }

      // Close loading dialog
      if (mounted) {
        Navigator.pop(context);
      }

      if (success) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening ${isUber ? 'Uber' : 'PickMe'} app...'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Wait a moment before closing the dialog
        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.pop(context, 'delivery_$provider');
      } else {
        if (!mounted) return;

        // Show more helpful error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open ${isUber ? 'Uber' : 'PickMe'} app. Please make sure the app is installed or try again.',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _selectDeliveryOption(provider),
            ),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) {
        Navigator.pop(context);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _selectManualPickup() {
    Navigator.pop(context, 'manual_pickup');
  }
}
