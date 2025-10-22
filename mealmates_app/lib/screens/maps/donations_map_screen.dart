// =============================================================================
// DONATIONS MAP SCREEN - INTERACTIVE DONATION LOCATIONS
// =============================================================================
// This screen displays all available donations on an interactive Google Map,
// allowing users to see donation locations geographically and navigate to them.
//
// KEY FEATURES:
// - Interactive map with donation markers
// - Custom markers for different donation types
// - Tap markers to view donation details
// - Filter donations by distance and type
// - Current location display
// - Navigation to donation details
//
// USAGE:
// - Browse donations geographically
// - Find nearby donations
// - Visual donation discovery
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Map type: Line 50 (change MapType.normal to MapType.satellite, etc.)
// - Default zoom: Line 60 (change 15.0 to different zoom level)
// - Marker colors: Lines 80, 90 (change marker colors)
// - Filter options: Line 42 (change 'all' to 'available', 'nearby', etc.)
// - Search radius: Line 100 (change radius value)
// - Add new filters: Add new filter options
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../providers/donation_provider.dart';
import '../../models/donation_model.dart';
import '../../services/google_maps_service.dart';
import '../../config/routes.dart';

class DonationsMapScreen extends StatefulWidget {
  const DonationsMapScreen({super.key});

  @override
  State<DonationsMapScreen> createState() => _DonationsMapScreenState();
}

class _DonationsMapScreenState extends State<DonationsMapScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  LatLng? _currentLocation;
  bool _isLoading = true;
  String _selectedFilter =
      'all'; // VIVA TIP: CHANGE THIS - Default filter (can change to 'available', 'nearby', etc.)

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      // Get current location
      _currentLocation = await GoogleMapsService.getCurrentLocation();

      // Load donations and create markers
      await _loadDonationsAndCreateMarkers();

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadDonationsAndCreateMarkers() async {
    final donationProvider = context.read<DonationProvider>();
    await donationProvider.loadAvailableDonations();

    _createMarkers();
  }

  void _createMarkers() {
    final donationProvider = context.read<DonationProvider>();
    final availableDonations = donationProvider.donations
        .where(
          (d) =>
              d.status.toLowerCase() == 'available' &&
              d.expiryDate.isAfter(DateTime.now()),
        )
        .toList();

    Set<Marker> newMarkers = {};

    // Add current location marker
    if (_currentLocation != null) {
      newMarkers.add(
        GoogleMapsService.createUserLocationMarker(
          markerId: 'current_location',
          position: _currentLocation!,
        ),
      );
    }

    // Add donation markers
    for (int i = 0; i < availableDonations.length; i++) {
      final donation = availableDonations[i];

      // Apply filter
      if (_selectedFilter != 'all') {
        if (_selectedFilter == 'nearby' && _currentLocation != null) {
          final distance = GoogleMapsService.calculateDistance(
            _currentLocation!,
            LatLng(donation.latitude ?? 0.0, donation.longitude ?? 0.0),
          );
          if (distance > 10) continue; // Only show donations within 10km
        }
      }

      // Only add markers for donations with valid coordinates
      if (donation.latitude != null && donation.longitude != null) {
        newMarkers.add(
          GoogleMapsService.createDonationMarker(
            markerId: 'donation_${donation.id}',
            position: LatLng(donation.latitude!, donation.longitude!),
            title: donation.foodName,
            snippet:
                '${donation.quantity} ${donation.quantityType} • ${donation.district}',
            onTap: () => _showDonationDetails(donation),
          ),
        );
      }
    }

    setState(() {
      _markers = newMarkers;
    });
  }

  void _showDonationDetails(DonationModel donation) {
    Navigator.pushNamed(
      context,
      AppRoutes.donationDetails,
      arguments: {'donationId': donation.id},
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    controller.setMapStyle(GoogleMapsService.mapStyle);
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _createMarkers();
  }

  Future<void> _centerOnCurrentLocation() async {
    if (_currentLocation != null && _mapController != null) {
      _mapController!.animateCamera(CameraUpdate.newLatLng(_currentLocation!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donations Map'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            onPressed: _centerOnCurrentLocation,
            icon: const Icon(Icons.my_location),
            tooltip: 'Center on my location',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filter buttons
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _buildFilterChip('all', 'All Donations')),
                      const SizedBox(width: 8),
                      Expanded(child: _buildFilterChip('nearby', 'Nearby')),
                    ],
                  ),
                ),

                // Map
                Expanded(
                  child: GoogleMap(
                    onMapCreated: _onMapCreated,
                    initialCameraPosition:
                        GoogleMapsService.getInitialCameraPosition(
                          target:
                              _currentLocation ??
                              GoogleMapsService.defaultLocation,
                          zoom: 12.0,
                        ),
                    markers: _markers,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: true,
                    mapType: MapType.normal,
                    minMaxZoomPreference: const MinMaxZoomPreference(8.0, 18.0),
                  ),
                ),

                // Info panel
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('Available Donations'),
                      const Spacer(),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('Your Location'),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedFilter == value;

    return GestureDetector(
      onTap: () => _onFilterChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF2E7D32)
              : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2E7D32)
                : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
