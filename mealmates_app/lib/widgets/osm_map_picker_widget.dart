// =============================================================================
// OSM MAP PICKER WIDGET - LOCATION SELECTION WITH OPENSTREETMAP
// =============================================================================
// This widget provides an interactive OpenStreetMap for location selection,
// allowing donors to pick precise locations for their donations.
//
// KEY FEATURES:
// - Interactive OSM map for location selection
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
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/openstreetmap_service.dart';
import '../config/colors.dart';

class OSMMapPickerWidget extends StatefulWidget {
  final LatLng? initialLocation;
  final String? title;

  const OSMMapPickerWidget({super.key, this.initialLocation, this.title});

  @override
  State<OSMMapPickerWidget> createState() => _OSMMapPickerWidgetState();
}

class _OSMMapPickerWidgetState extends State<OSMMapPickerWidget> {
  LatLng? _selectedLocation;
  LatLng? _currentLocation;
  String? _selectedAddress;
  bool _isLoading = true;
  bool _isValidLocation = false;
  MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      // Get current location
      _currentLocation = await OpenStreetMapService.getCurrentLocation();

      // Set initial location - prioritize current location, fallback to Sri Lanka center
      if (_selectedLocation == null) {
        if (_currentLocation != null &&
            OpenStreetMapService.isWithinSriLankaBounds(_currentLocation!)) {
          _selectedLocation = _currentLocation;
        } else {
          _selectedLocation = OpenStreetMapService.defaultLocation;
        }
      }

      // Get address for selected location
      if (_selectedLocation != null) {
        await _updateAddressForLocation(_selectedLocation!);
      }

      // Move map to the selected location after a short delay to ensure map is loaded
      if (_selectedLocation != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          try {
            _mapController.move(_selectedLocation!, 15.0);
          } catch (e) {}
        });
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      // Fallback to Sri Lanka center if everything fails
      _selectedLocation = OpenStreetMapService.defaultLocation;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateAddressForLocation(LatLng location) async {
    try {
      final address = await OpenStreetMapService.reverseGeocode(location);
      setState(() {
        _selectedAddress = address ?? 'Address not found';
        _isValidLocation = OpenStreetMapService.isValidLocation(location);
      });
    } catch (e) {
      setState(() {
        _selectedAddress = 'Address not found';
        _isValidLocation = OpenStreetMapService.isValidLocation(location);
      });
    }
  }

  void _onMapTap(TapPosition tapPosition, LatLng location) {
    setState(() {
      _selectedLocation = location;
    });
    _updateAddressForLocation(location);
  }

  Future<void> _centerOnCurrentLocation() async {
    try {
      // Try to get current location again
      _currentLocation = await OpenStreetMapService.getCurrentLocation();

      if (_currentLocation != null) {
        if (OpenStreetMapService.isWithinSriLankaBounds(_currentLocation!)) {
          _mapController.move(_currentLocation!, 15.0);
          setState(() {
            _selectedLocation = _currentLocation;
          });
          await _updateAddressForLocation(_currentLocation!);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 8),
                    Text('Location found and centered!'),
                  ],
                ),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.white),
                    SizedBox(width: 8),
                    Text('Location is outside Sri Lanka. Centering on Colombo.'),
                  ],
                ),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 3),
              ),
            );
          }
          // Center on Colombo instead
          _mapController.move(OpenStreetMapService.defaultLocation, 15.0);
          setState(() {
            _selectedLocation = OpenStreetMapService.defaultLocation;
          });
          await _updateAddressForLocation(OpenStreetMapService.defaultLocation);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.location_off, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Location access denied. Please enable location services.',
                  ),
                ],
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error getting location: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _centerOnSriLanka() async {
    try {
      _mapController.move(OpenStreetMapService.defaultLocation, 12.0);
      setState(() {
        _selectedLocation = OpenStreetMapService.defaultLocation;
      });
      await _updateAddressForLocation(OpenStreetMapService.defaultLocation);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.public, color: Colors.white),
                SizedBox(width: 8),
                Text('Centered on Sri Lanka'),
              ],
            ),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error centering on Sri Lanka: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _confirmLocation() {
    if (_selectedLocation != null) {
      // Return the result to the calling screen
      Navigator.of(
        context,
      ).pop({'coordinates': _selectedLocation!, 'address': _selectedAddress});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a location on the map'),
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
            onPressed: _centerOnSriLanka,
            icon: const Icon(Icons.public),
            tooltip: 'Center on Sri Lanka',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading map and finding your location...',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Map
                Expanded(
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter:
                              _selectedLocation ??
                              OpenStreetMapService.defaultLocation,
                          initialZoom: 15.0,
                          minZoom: OpenStreetMapService.minZoom,
                          maxZoom: OpenStreetMapService.maxZoom,
                          onTap: _onMapTap,
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.all,
                          ),
                        ),
                        children: [
                          // Tile layer
                          OpenStreetMapService.cartoDBPositronTileLayer,

                          // Markers layer
                          MarkerLayer(
                            markers: [
                              // Current location marker
                              if (_currentLocation != null)
                                OpenStreetMapService.createUserLocationMarker(
                                  markerId: 'current_location',
                                  position: _currentLocation!,
                                ),

                              // Selected location marker
                              if (_selectedLocation != null)
                                OpenStreetMapService.createSelectedLocationMarker(
                                  markerId: 'selected_location',
                                  position: _selectedLocation!,
                                ),
                            ],
                          ),
                        ],
                      ),

                      // Instructions overlay
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Select Donation Location',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tap anywhere on the map to select your location. The map is constrained to Sri Lanka.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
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
                        color: Colors.black.withValues(alpha: 0.1),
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
                          'Coordinates: ${_selectedLocation!.latitude.toStringAsFixed(6)}, ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (!_isValidLocation)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: Colors.red.withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.warning,
                                  color: Colors.red,
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Location is outside Sri Lanka',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ] else
                        const Text(
                          'Tap on the map to select a location',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),

                      const SizedBox(height: 16),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                side: BorderSide(color: AppColors.primary),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed:
                                  _selectedLocation != null && _isValidLocation
                                  ? _confirmLocation
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                disabledBackgroundColor: Colors.grey,
                              ),
                              child: const Text('Confirm Location'),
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
