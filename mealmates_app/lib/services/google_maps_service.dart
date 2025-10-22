// =============================================================================
// GOOGLE MAPS SERVICE - INTERACTIVE MAP INTEGRATION
// =============================================================================
// This service provides Google Maps functionality for the MealMates app,
// including map display, location picking, and distance calculations.
//
// KEY FEATURES:
// - Interactive map display with custom markers
// - Location picker for donation pickup points
// - Distance calculation between locations
// - Address geocoding and reverse geocoding
// - Custom map styling and markers
//
// USAGE:
// - Display maps in donation creation/editing
// - Show donation locations on interactive maps
// - Allow users to pick precise locations
// - Calculate distances for matching
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class GoogleMapsService {
  // ===== MAP CONFIGURATION =====

  /// Default map camera position (Colombo, Sri Lanka)
  static const LatLng defaultLocation = LatLng(6.9271, 79.8612);

  /// Default zoom level for map display
  static const double defaultZoom = 12.0;

  /// Maximum zoom level for precise location selection
  static const double maxZoom = 18.0;

  /// Minimum zoom level for overview
  static const double minZoom = 8.0;

  // ===== CUSTOM MAP STYLING =====

  /// Custom map style for a cleaner, more professional look
  static const String mapStyle = '''
  [
    {
      "featureType": "all",
      "elementType": "geometry.fill",
      "stylers": [
        {
          "weight": "2.00"
        }
      ]
    },
    {
      "featureType": "all",
      "elementType": "geometry.stroke",
      "stylers": [
        {
          "color": "#9c9c9c"
        }
      ]
    },
    {
      "featureType": "all",
      "elementType": "labels.text",
      "stylers": [
        {
          "visibility": "on"
        }
      ]
    },
    {
      "featureType": "landscape",
      "elementType": "all",
      "stylers": [
        {
          "color": "#f2f2f2"
        }
      ]
    },
    {
      "featureType": "landscape",
      "elementType": "geometry.fill",
      "stylers": [
        {
          "color": "#ffffff"
        }
      ]
    },
    {
      "featureType": "landscape.man_made",
      "elementType": "geometry.fill",
      "stylers": [
        {
          "color": "#ffffff"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "all",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "all",
      "stylers": [
        {
          "saturation": -100
        },
        {
          "lightness": 45
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "geometry.fill",
      "stylers": [
        {
          "color": "#eeeeee"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#7b7b7b"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "labels.text.stroke",
      "stylers": [
        {
          "color": "#ffffff"
        }
      ]
    },
    {
      "featureType": "road.highway",
      "elementType": "all",
      "stylers": [
        {
          "visibility": "simplified"
        }
      ]
    },
    {
      "featureType": "road.arterial",
      "elementType": "labels.icon",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "transit",
      "elementType": "all",
      "stylers": [
        {
          "visibility": "off"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "all",
      "stylers": [
        {
          "color": "#46bcec"
        },
        {
          "visibility": "on"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "geometry.fill",
      "stylers": [
        {
          "color": "#c8d7d4"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#070707"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "labels.text.stroke",
      "stylers": [
        {
          "color": "#ffffff"
        }
      ]
    }
  ]
  ''';

  // ===== LOCATION METHODS =====

  /// Get current user location
  static Future<LatLng?> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Get current position with timeout
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      final location = LatLng(position.latitude, position.longitude);

      // Validate that location is within Sri Lanka
      if (isWithinSriLanka(location)) {
        return location;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Convert coordinates to address
  static Future<String?> getAddressFromCoordinates(LatLng coordinates) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coordinates.latitude,
        coordinates.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        // Try to get a meaningful location name
        String? locationName;

        // Priority order for location identification
        if (place.locality?.isNotEmpty == true) {
          locationName = place.locality;
        } else if (place.subLocality?.isNotEmpty == true) {
          locationName = place.subLocality;
        } else if (place.administrativeArea?.isNotEmpty == true) {
          locationName = place.administrativeArea;
        } else if (place.subAdministrativeArea?.isNotEmpty == true) {
          locationName = place.subAdministrativeArea;
        }

        // If we have a location name, format as City, District, Province
        if (locationName != null && locationName.isNotEmpty) {
          List<String> addressParts = [];

          // Add city/locality
          addressParts.add(locationName);

          // Add district (subAdministrativeArea or administrativeArea)
          String? district;
          if (place.subAdministrativeArea?.isNotEmpty == true) {
            district = place.subAdministrativeArea;
          } else if (place.administrativeArea?.isNotEmpty == true &&
              place.administrativeArea != locationName) {
            district = place.administrativeArea;
          }

          if (district != null && district.isNotEmpty) {
            addressParts.add(district);
          }

          // Add province (administrativeArea if not already used as district)
          if (place.administrativeArea?.isNotEmpty == true &&
              place.administrativeArea != district) {
            String province = _formatProvinceName(place.administrativeArea!);
            addressParts.add(province);
          }

          return addressParts.join(', ');
        }

        // Fallback: try to determine area based on coordinates (Sri Lanka regions)
        return _getSriLankaRegionFromCoordinates(coordinates);
      }

      // Final fallback
      return _getSriLankaRegionFromCoordinates(coordinates);
    } catch (e) {
      // Return region based on coordinates as fallback
      return _getSriLankaRegionFromCoordinates(coordinates);
    }
  }

  /// Format province name consistently
  static String _formatProvinceName(String province) {
    // Ensure province names are properly formatted
    if (province.toLowerCase().contains('western')) {
      return 'Western Province';
    } else if (province.toLowerCase().contains('central')) {
      return 'Central Province';
    } else if (province.toLowerCase().contains('southern')) {
      return 'Southern Province';
    } else if (province.toLowerCase().contains('eastern')) {
      return 'Eastern Province';
    } else if (province.toLowerCase().contains('northern')) {
      return 'Northern Province';
    } else if (province.toLowerCase().contains('north western')) {
      return 'North Western Province';
    } else if (province.toLowerCase().contains('north central')) {
      return 'North Central Province';
    } else if (province.toLowerCase().contains('sabaragamuwa')) {
      return 'Sabaragamuwa Province';
    } else if (province.toLowerCase().contains('uva')) {
      return 'Uva Province';
    } else {
      return province.endsWith('Province') ? province : '$province Province';
    }
  }

  /// Get Sri Lanka region based on coordinates
  static String _getSriLankaRegionFromCoordinates(LatLng coordinates) {
    final lat = coordinates.latitude;
    final lng = coordinates.longitude;

    // Major cities and regions in Sri Lanka - formatted as City, District, Province
    if (lat >= 6.8 && lat <= 7.0 && lng >= 79.8 && lng <= 80.0) {
      return 'Colombo, Colombo, Western Province';
    } else if (lat >= 7.2 && lat <= 7.4 && lng >= 80.5 && lng <= 80.7) {
      return 'Kandy, Kandy, Central Province';
    } else if (lat >= 6.0 && lat <= 6.2 && lng >= 80.2 && lng <= 80.4) {
      return 'Galle, Galle, Southern Province';
    } else if (lat >= 7.7 && lat <= 7.9 && lng >= 81.6 && lng <= 81.8) {
      return 'Trincomalee, Trincomalee, Eastern Province';
    } else if (lat >= 8.3 && lat <= 8.5 && lng >= 80.3 && lng <= 80.5) {
      return 'Anuradhapura, Anuradhapura, North Central Province';
    } else if (lat >= 6.2 && lat <= 6.4 && lng >= 80.0 && lng <= 80.2) {
      return 'Matara, Matara, Southern Province';
    } else if (lat >= 7.0 && lat <= 7.2 && lng >= 80.0 && lng <= 80.2) {
      return 'Kalutara, Kalutara, Western Province';
    } else if (lat >= 6.4 && lat <= 6.6 && lng >= 80.0 && lng <= 80.2) {
      return 'Hambantota, Hambantota, Southern Province';
    } else if (lat >= 7.4 && lat <= 7.6 && lng >= 80.3 && lng <= 80.5) {
      return 'Kurunegala, Kurunegala, North Western Province';
    } else if (lat >= 6.6 && lat <= 6.8 && lng >= 80.0 && lng <= 80.2) {
      return 'Ratnapura, Ratnapura, Sabaragamuwa Province';
    } else if (lat >= 7.6 && lat <= 7.8 && lng >= 80.7 && lng <= 80.9) {
      return 'Nuwara Eliya, Nuwara Eliya, Central Province';
    } else if (lat >= 6.8 && lat <= 7.0 && lng >= 80.0 && lng <= 80.2) {
      return 'Negombo, Gampaha, Western Province';
    } else if (lat >= 7.0 && lat <= 7.2 && lng >= 80.2 && lng <= 80.4) {
      return 'Kegalle, Kegalle, Sabaragamuwa Province';
    } else {
      // General region based on coordinates
      if (lat >= 6.0 && lat <= 7.0 && lng >= 79.5 && lng <= 80.5) {
        return 'Western Region, Western Province';
      } else if (lat >= 7.0 && lat <= 8.0 && lng >= 80.0 && lng <= 81.0) {
        return 'Central Region, Central Province';
      } else if (lat >= 6.0 && lat <= 8.0 && lng >= 81.0 && lng <= 82.0) {
        return 'Eastern Region, Eastern Province';
      } else {
        return 'Sri Lanka';
      }
    }
  }

  /// Convert address to coordinates
  static Future<LatLng?> getCoordinatesFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        Location location = locations[0];
        return LatLng(location.latitude, location.longitude);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Calculate distance between two points in kilometers
  static double calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
          point1.latitude,
          point1.longitude,
          point2.latitude,
          point2.longitude,
        ) /
        1000; // Convert to kilometers
  }

  // ===== MAP MARKERS =====

  /// Create a custom marker for donations
  static Marker createDonationMarker({
    required String markerId,
    required LatLng position,
    required String title,
    String? snippet,
    VoidCallback? onTap,
  }) {
    return Marker(
      markerId: MarkerId(markerId),
      position: position,
      infoWindow: InfoWindow(title: title, snippet: snippet),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      onTap: onTap,
    );
  }

  /// Create a custom marker for user location
  static Marker createUserLocationMarker({
    required String markerId,
    required LatLng position,
  }) {
    return Marker(
      markerId: MarkerId(markerId),
      position: position,
      infoWindow: const InfoWindow(title: 'Your Location'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    );
  }

  /// Create a custom marker for pickup points
  static Marker createPickupMarker({
    required String markerId,
    required LatLng position,
    required String title,
    String? snippet,
    VoidCallback? onTap,
  }) {
    return Marker(
      markerId: MarkerId(markerId),
      position: position,
      infoWindow: InfoWindow(title: title, snippet: snippet),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      onTap: onTap,
    );
  }

  // ===== MAP CONFIGURATION =====

  /// Get initial camera position
  static CameraPosition getInitialCameraPosition({
    LatLng? target,
    double? zoom,
  }) {
    return CameraPosition(
      target: target ?? defaultLocation,
      zoom: zoom ?? defaultZoom,
    );
  }

  /// Get map configuration
  static Map<String, dynamic> getMapConfiguration() {
    return {
      'mapType': MapType.normal,
      'zoomControlsEnabled': true,
      'compassEnabled': true,
      'mapToolbarEnabled': true,
      'myLocationButtonEnabled': true,
      'myLocationEnabled': true,
      'zoomGesturesEnabled': true,
      'scrollGesturesEnabled': true,
      'tiltGesturesEnabled': false,
      'rotateGesturesEnabled': true,
      'minMaxZoomPreference': MinMaxZoomPreference(minZoom, maxZoom),
    };
  }

  // ===== UTILITY METHODS =====

  /// Check if location is within Sri Lanka bounds
  static bool isWithinSriLanka(LatLng location) {
    // Sri Lanka approximate bounds
    const double minLat = 5.9;
    const double maxLat = 9.8;
    const double minLng = 79.7;
    const double maxLng = 81.9;

    return location.latitude >= minLat &&
        location.latitude <= maxLat &&
        location.longitude >= minLng &&
        location.longitude <= maxLng;
  }

  /// Get formatted distance string
  static String getFormattedDistance(double distanceInKm) {
    if (distanceInKm < 1) {
      return '${(distanceInKm * 1000).round()}m';
    } else {
      return '${distanceInKm.toStringAsFixed(1)}km';
    }
  }

  /// Get formatted address for display
  static String getFormattedAddress(Placemark placemark) {
    List<String> addressParts = [];

    if (placemark.street?.isNotEmpty == true) {
      addressParts.add(placemark.street!);
    }
    if (placemark.locality?.isNotEmpty == true) {
      addressParts.add(placemark.locality!);
    }
    if (placemark.administrativeArea?.isNotEmpty == true) {
      addressParts.add(placemark.administrativeArea!);
    }

    return addressParts.join(', ');
  }
}
