// =============================================================================
// LOCATION SERVICE - GPS AND GEOCODING FUNCTIONALITY
// =============================================================================
// This service handles all location-related operations including GPS positioning,
// geocoding, distance calculations, and location permissions.
//
// KEY FEATURES:
// - Current location detection with high accuracy
// - Location permission handling
// - Geocoding (address to coordinates)
// - Reverse geocoding (coordinates to address)
// - Distance calculations using Haversine formula
// - Location validation and error handling
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Earth radius: Line 7 (change 6371 to different radius)
// - Accuracy threshold: Line 45 (change 100 to different accuracy limit)
// - Timeout duration: Line 37 (change Duration(seconds: 15))
// - Default accuracy: Line 36 (change LocationAccuracy.bestForNavigation)
// - Distance units: Change from kilometers to miles
// =============================================================================

import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  // Earth's radius in kilometers
  static const double earthRadius =
      6371; // VIVA TIP: CHANGE THIS - Earth radius (can change to 3959 for miles)

  // Get current location with enhanced accuracy and error handling
  static Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      // Check if location services are enabled
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      // Check location permissions
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Get current position with enhanced settings for better accuracy
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy
            .bestForNavigation, // VIVA TIP: CHANGE THIS - Location accuracy (can change to LocationAccuracy.high, etc.)
        timeLimit: const Duration(
          seconds:
              15, // VIVA TIP: CHANGE THIS - Timeout duration (can change to 10, 20, 30 seconds)
        ), // Longer timeout for better accuracy
        forceAndroidLocationManager:
            false, // Use FusedLocationProvider for better accuracy
      );

      // Validate position accuracy
      if (position.accuracy > 100) {
        // VIVA TIP: CHANGE THIS - Accuracy threshold (can change to 50, 200, 500 meters)
        // If accuracy is worse than 100 meters, try again with different settings
        final retryPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10),
        );

        if (retryPosition.accuracy < position.accuracy) {
          return retryPosition;
        }
      }

      return position;
    } catch (e) {
      return null;
    }
  }

  // Get location with address and enhanced validation
  static Future<Map<String, dynamic>?> getLocationWithAddress() async {
    try {
      final position = await getCurrentLocation();
      if (position == null) {
        return null;
      }

      final address = await getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'address': address ?? 'Unknown Location',
        'accuracy': position.accuracy,
        'timestamp': position.timestamp,
        'altitude': position.altitude,
        'speed': position.speed,
        'heading': position.heading,
      };
    } catch (e) {
      return null;
    }
  }

  // Calculate distance between two points using Haversine formula
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    try {
      // Input validation
      if (lat1.abs() > 90 || lat2.abs() > 90) {
        return double.infinity;
      }
      if (lon1.abs() > 180 || lon2.abs() > 180) {
        return double.infinity;
      }

      // Handle same location
      if (lat1 == lat2 && lon1 == lon2) {
        return 0.0;
      }

      // Convert degrees to radians
      final double lat1Rad = _degreesToRadians(lat1);
      final double lon1Rad = _degreesToRadians(lon1);
      final double lat2Rad = _degreesToRadians(lat2);
      final double lon2Rad = _degreesToRadians(lon2);

      // Haversine formula
      final double dLat = lat2Rad - lat1Rad;
      final double dLon = lon2Rad - lon1Rad;

      final double a =
          sin(dLat / 2) * sin(dLat / 2) +
          cos(lat1Rad) * cos(lat2Rad) * sin(dLon / 2) * sin(dLon / 2);
      final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

      final double distance = earthRadius * c;

      // Validate result
      if (distance.isNaN || distance.isInfinite || distance < 0) {
        return _calculateDistanceSimple(lat1, lon1, lat2, lon2);
      }

      // Return 0 for very small distances (sub-meter precision)
      return distance < 0.001 ? 0.0 : distance;
    } catch (e) {
      // Fallback to simple calculation
      return _calculateDistanceSimple(lat1, lon1, lat2, lon2);
    }
  }

  // Simple distance calculation as fallback (approximation for small distances)
  static double _calculateDistanceSimple(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    try {
      // Simple Euclidean distance with Earth's curvature adjustment
      final double latDiff = (lat2 - lat1) * 111.32; // km per degree latitude
      final double lonDiff =
          (lon2 - lon1) *
          111.32 *
          cos(_degreesToRadians((lat1 + lat2) / 2)); // km per degree longitude

      final double distance = sqrt(latDiff * latDiff + lonDiff * lonDiff);

      return distance.isFinite && distance >= 0 ? distance : double.infinity;
    } catch (e) {
      return double.infinity;
    }
  }

  // Convert degrees to radians
  static double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  // Get address from coordinates with enhanced error handling and Sri Lanka formatting
  static Future<String?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String address = '';
        List<String> addressParts = [];

        // Build address in order of specificity (most specific first)
        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          addressParts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }

        // Join address parts with commas
        address = addressParts.join(', ');

        // If we have a very detailed address, try to make it more readable
        if (address.length > 100) {
          // Keep only the most important parts for very long addresses
          List<String> importantParts = [];
          if (place.street != null && place.street!.isNotEmpty) {
            importantParts.add(place.street!);
          }
          if (place.locality != null && place.locality!.isNotEmpty) {
            importantParts.add(place.locality!);
          }
          if (place.administrativeArea != null &&
              place.administrativeArea!.isNotEmpty) {
            importantParts.add(place.administrativeArea!);
          }
          address = importantParts.join(', ');
        }

        return address.isNotEmpty ? address : 'Unknown Location';
      }
    } catch (e) {
      // Error getting address
    }
    return null;
  }

  // Get coordinates from address with better error handling
  static Future<Map<String, double>?> getCoordinatesFromAddress(
    String address,
  ) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        return {
          'latitude': locations.first.latitude,
          'longitude': locations.first.longitude,
        };
      }
    } catch (e) {
      // Error getting coordinates
    }
    return null;
  }

  // Robust distance calculation with fallback and validation
  static double calculateDistanceRobust(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final distance = calculateDistance(lat1, lon1, lat2, lon2);

    // If primary calculation fails, ensure we return a valid result
    if (distance.isInfinite || distance.isNaN || distance < 0) {
      return 999999.0; // Very large distance to sort last
    }

    return distance;
  }

  // Format distance for display
  static String formatDistance(double distanceInKm) {
    if (distanceInKm >= 999999.0) {
      return '???'; // Unknown distance
    } else if (distanceInKm < 1) {
      return '${(distanceInKm * 1000).round()}m';
    } else if (distanceInKm < 10) {
      return '${distanceInKm.toStringAsFixed(1)}km';
    } else {
      return '${distanceInKm.round()}km';
    }
  }

  // Check if location is within radius
  static bool isWithinRadius(
    double userLat,
    double userLon,
    double targetLat,
    double targetLon,
    double radiusKm,
  ) {
    final distance = calculateDistance(userLat, userLon, targetLat, targetLon);
    return distance <= radiusKm;
  }

  // Get nearby donations based on location
  static List<Map<String, dynamic>> getNearbyDonations(
    List<Map<String, dynamic>> donations,
    double userLat,
    double userLon,
    double radiusKm,
  ) {
    return donations.where((donation) {
      final donationLat = donation['latitude'] as double?;
      final donationLon = donation['longitude'] as double?;

      if (donationLat == null || donationLon == null) return false;

      return isWithinRadius(
        userLat,
        userLon,
        donationLat,
        donationLon,
        radiusKm,
      );
    }).toList();
  }

  // Sort donations by distance
  static List<Map<String, dynamic>> sortByDistance(
    List<Map<String, dynamic>> donations,
    double userLat,
    double userLon,
  ) {
    final List<Map<String, dynamic>> sortedDonations = List.from(donations);

    sortedDonations.sort((a, b) {
      final aLat = a['latitude'] as double? ?? 0.0;
      final aLon = a['longitude'] as double? ?? 0.0;
      final bLat = b['latitude'] as double? ?? 0.0;
      final bLon = b['longitude'] as double? ?? 0.0;

      final distanceA = calculateDistance(userLat, userLon, aLat, aLon);
      final distanceB = calculateDistance(userLat, userLon, bLat, bLon);

      return distanceA.compareTo(distanceB);
    });

    return sortedDonations;
  }

  // Check location permissions
  static Future<bool> checkLocationPermissions() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        return permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always;
      }

      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      return false;
    }
  }

  // Get location status message
  static Future<String> getLocationStatusMessage() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return 'Location services are disabled. Please enable location services in your device settings.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      switch (permission) {
        case LocationPermission.denied:
          return 'Location permission is denied. Please grant location permission to use this feature.';
        case LocationPermission.deniedForever:
          return 'Location permissions are permanently denied. Please enable location permissions in your device settings.';
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          return 'Location permission granted.';
        default:
          return 'Unknown location permission status.';
      }
    } catch (e) {
      return 'Error checking location status: $e';
    }
  }

  // Get location with fallback to last known location
  static Future<Map<String, dynamic>?> getLocationWithFallback() async {
    try {
      // Try to get current location first
      final currentLocation = await getLocationWithAddress();
      if (currentLocation != null) {
        return currentLocation;
      }

      // Fallback to last known location
      final lastKnownPosition = await Geolocator.getLastKnownPosition();
      if (lastKnownPosition != null) {
        final address = await getAddressFromCoordinates(
          lastKnownPosition.latitude,
          lastKnownPosition.longitude,
        );

        return {
          'latitude': lastKnownPosition.latitude,
          'longitude': lastKnownPosition.longitude,
          'address': address ?? 'Unknown Location',
          'accuracy': lastKnownPosition.accuracy,
          'timestamp': lastKnownPosition.timestamp,
          'isLastKnown': true, // Flag to indicate this is last known location
        };
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
