// =============================================================================
// MAP PICKER SCREEN - LOCATION SELECTION
// =============================================================================
// This screen allows users to pick a precise location on a map for donation
// pickup points or other location-based features.
//
// KEY FEATURES:
// - Interactive map for location selection
// - Tap to select location
// - Address display and validation
// - Current location centering
// - Sri Lanka bounds validation
// - Confirmation with selected coordinates
//
// USAGE:
// - Donation creation/editing location selection
// - Pickup point selection
// - Address validation and geocoding
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/google_maps_service.dart';

class MapPickerScreen extends StatefulWidget {
  final LatLng? initialLocation;
  final String? title;

  const MapPickerScreen({super.key, this.initialLocation, this.title});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  GoogleMapController? _mapController;
  LatLng? _selectedLocation;
  LatLng? _currentLocation;
  String? _selectedAddress;
  bool _isLoading = true;
  bool _isValidLocation = false;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      // Get current location
      _currentLocation = await GoogleMapsService.getCurrentLocation();

      // Set initial location
      if (_selectedLocation == null) {
        _selectedLocation =
            _currentLocation ?? GoogleMapsService.defaultLocation;
      }

      // Get address for selected location
      await _updateSelectedLocation(_selectedLocation!);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateSelectedLocation(LatLng location) async {
    setState(() {
      _selectedLocation = location;
    });

    // Validate location is within Sri Lanka
    _isValidLocation = GoogleMapsService.isWithinSriLanka(location);

    // Get address for the location
    _selectedAddress = await GoogleMapsService.getAddressFromCoordinates(
      location,
    );

    setState(() {});
  }

  void _onMapTap(LatLng location) {
    _updateSelectedLocation(location);
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    controller.setMapStyle(GoogleMapsService.mapStyle);
  }

  Future<void> _centerOnCurrentLocation() async {
    if (_currentLocation != null && _mapController != null) {
      _mapController!.animateCamera(CameraUpdate.newLatLng(_currentLocation!));
      await _updateSelectedLocation(_currentLocation!);
    }
  }

  void _confirmSelection() {
    if (_selectedLocation != null && _isValidLocation) {
      Navigator.pop(context, {
        'location': _selectedLocation,
        'address': _selectedAddress,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a valid location within Sri Lanka'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'Select Location'),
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
                // Map
                Expanded(
                  child: Stack(
                    children: [
                      GoogleMap(
                        onMapCreated: _onMapCreated,
                        onTap: _onMapTap,
                        initialCameraPosition:
                            GoogleMapsService.getInitialCameraPosition(
                              target:
                                  _selectedLocation ??
                                  GoogleMapsService.defaultLocation,
                              zoom: 15.0,
                            ),
                        markers: _selectedLocation != null
                            ? {
                                Marker(
                                  markerId: const MarkerId('selected_location'),
                                  position: _selectedLocation!,
                                  infoWindow: const InfoWindow(
                                    title: 'Selected Location',
                                  ),
                                  icon: BitmapDescriptor.defaultMarkerWithHue(
                                    BitmapDescriptor.hueRed,
                                  ),
                                ),
                              }
                            : {},
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: true,
                        mapType: MapType.normal,
                        minMaxZoomPreference: const MinMaxZoomPreference(
                          8.0,
                          18.0,
                        ),
                      ),

                      // Center crosshair
                      const Center(
                        child: Icon(Icons.add, color: Colors.red, size: 30),
                      ),
                    ],
                  ),
                ),

                // Location info panel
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Selected location info
                      if (_selectedLocation != null) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: _isValidLocation
                                  ? Colors.green
                                  : Colors.red,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedAddress ?? 'Loading address...',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}, '
                          'Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              _isValidLocation
                                  ? Icons.check_circle
                                  : Icons.error,
                              color: _isValidLocation
                                  ? Colors.green
                                  : Colors.red,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _isValidLocation
                                  ? 'Valid location in Sri Lanka'
                                  : 'Location outside Sri Lanka',
                              style: TextStyle(
                                fontSize: 12,
                                color: _isValidLocation
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                side: const BorderSide(
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isValidLocation
                                  ? _confirmSelection
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: const Text(
                                'Confirm',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
