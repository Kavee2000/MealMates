// =============================================================================
// OSM DONATIONS MAP WIDGET - INTERACTIVE DONATION LOCATIONS
// =============================================================================
// This widget displays all available donations on an interactive OpenStreetMap,
// allowing recipients to see donation locations geographically and navigate to them.
//
// KEY FEATURES:
// - Interactive OSM map with donation markers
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
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/donation_provider.dart';
import '../models/donation_model.dart';
import '../services/openstreetmap_service.dart';
import '../config/colors.dart';
import '../config/routes.dart';

class OSMDonationsMapWidget extends StatefulWidget {
  final Function(DonationModel donation)? onDonationSelected;
  final bool showFilters;
  final String? title;
  final LatLng? initialCenter;

  const OSMDonationsMapWidget({
    super.key,
    this.onDonationSelected,
    this.showFilters = true,
    this.title,
    this.initialCenter,
  });

  @override
  State<OSMDonationsMapWidget> createState() => _OSMDonationsMapWidgetState();
}

class _OSMDonationsMapWidgetState extends State<OSMDonationsMapWidget> {
  MapController _mapController = MapController();
  LatLng? _currentLocation;
  bool _isLoading = true;
  String _selectedFilter = 'all';
  List<DonationModel> _availableDonations = [];

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      // Get current location
      _currentLocation = await OpenStreetMapService.getCurrentLocation();

      // Load donations
      await _loadDonations();

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadDonations() async {
    final donationProvider = context.read<DonationProvider>();
    await donationProvider.loadAvailableDonations();

    setState(() {
      _availableDonations = donationProvider.donations
          .where(
            (d) =>
                d.status.toLowerCase() == 'available' &&
                d.expiryDate.isAfter(DateTime.now()) &&
                d.latitude != null &&
                d.longitude != null,
          )
          .toList();
    });
  }

  List<Marker> _createMarkers() {
    List<Marker> markers = [];

    // Add current location marker
    if (_currentLocation != null) {
      markers.add(
        OpenStreetMapService.createUserLocationMarker(
          markerId: 'current_location',
          position: _currentLocation!,
        ),
      );
    }

    // Add donation markers
    for (final donation in _availableDonations) {
      // Apply filter
      if (_selectedFilter == 'nearby' && _currentLocation != null) {
        final distance = OpenStreetMapService.calculateDistance(
          _currentLocation!,
          LatLng(donation.latitude!, donation.longitude!),
        );
        if (distance > 10) continue; // Only show donations within 10km
      }

      markers.add(
        OpenStreetMapService.createDonationMarker(
          markerId: 'donation_${donation.id}',
          position: LatLng(donation.latitude!, donation.longitude!),
          title: donation.foodName,
          snippet:
              '${donation.quantity} ${donation.quantityType} • ${donation.district}',
          onTap: () => _showDonationDetails(donation),
        ),
      );
    }

    return markers;
  }

  void _showDonationDetails(DonationModel donation) {
    if (widget.onDonationSelected != null) {
      widget.onDonationSelected!(donation);
    } else {
      Navigator.pushNamed(
        context,
        AppRoutes.donationDetails,
        arguments: {'donationId': donation.id},
      );
    }
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
  }

  Future<void> _centerOnCurrentLocation() async {
    if (_currentLocation != null) {
      _mapController.move(_currentLocation!, 15.0);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to get current location'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _refreshDonations() async {
    setState(() {
      _isLoading = true;
    });
    await _loadDonations();
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'Donations Map'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            onPressed: _centerOnCurrentLocation,
            icon: const Icon(Icons.my_location),
            tooltip: 'Center on my location',
          ),
          IconButton(
            onPressed: _refreshDonations,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh donations',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filter buttons
                if (widget.showFilters)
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
                        Expanded(
                          child: _buildFilterChip('all', 'All Donations'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: _buildFilterChip('nearby', 'Nearby')),
                      ],
                    ),
                  ),

                // Map
                Expanded(
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter:
                          widget.initialCenter ??
                          _currentLocation ??
                          OpenStreetMapService.defaultLocation,
                      initialZoom: 12.0,
                      minZoom: OpenStreetMapService.minZoom,
                      maxZoom: OpenStreetMapService.maxZoom,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all,
                      ),
                    ),
                    children: [
                      // Tile layer
                      OpenStreetMapService.cartoDBPositronTileLayer,

                      // Markers layer
                      MarkerLayer(markers: _createMarkers()),
                    ],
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
                      const Spacer(),
                      Text(
                        '${_availableDonations.length} donations',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
          color: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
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
