// =============================================================================
// OPENSTREETMAP SERVICE - OSM INTEGRATION (FIXED VERSION)
// =============================================================================
// This service provides OpenStreetMap functionality for the MealMates app,
// including map display, location picking, and distance calculations.
//
// KEY FEATURES:
// - Interactive OSM map display with custom markers
// - Location picker for donation pickup points
// - Distance calculation between locations
// - Address geocoding using Nominatim API
// - Custom map styling and markers
//
// USAGE:
// - Display OSM maps in donation creation/editing
// - Show donation locations on interactive OSM maps
// - Allow users to pick precise locations
// - Calculate distances for matching
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class OpenStreetMapService {
  // ===== MAP CONFIGURATION =====

  /// Default map center (Colombo, Sri Lanka)
  static const LatLng defaultLocation = LatLng(6.9271, 79.8612);

  /// Default zoom level for map display
  static const double defaultZoom = 12.0;

  /// Maximum zoom level for precise location selection
  static const double maxZoom = 18.0;

  /// Minimum zoom level for overview
  static const double minZoom = 8.0;

  // ===== TILE LAYERS =====

  /// OpenStreetMap tile layer configuration
  static TileLayer get openStreetMapTileLayer => TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'com.mealmates.app',
    maxZoom: 18,
  );

  /// CartoDB Positron tile layer (light theme)
  static TileLayer get cartoDBPositronTileLayer => TileLayer(
    urlTemplate:
        'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
    subdomains: ['a', 'b', 'c', 'd'],
    userAgentPackageName: 'com.mealmates.app',
    maxZoom: 18,
  );

  /// CartoDB Dark Matter tile layer (dark theme)
  static TileLayer get cartoDBDarkTileLayer => TileLayer(
    urlTemplate:
        'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
    subdomains: ['a', 'b', 'c', 'd'],
    userAgentPackageName: 'com.mealmates.app',
    maxZoom: 18,
  );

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
      if (isWithinSriLankaBounds(location)) {
        return location;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Calculate distance between two points in kilometers
  static double calculateDistance(LatLng point1, LatLng point2) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Kilometer, point1, point2);
  }

  /// Get initial camera position for map
  static MapCamera getInitialCameraPosition({
    required LatLng target,
    double zoom = defaultZoom,
  }) {
    return MapCamera(
      center: target,
      zoom: zoom,
      crs: const Epsg3857(),
      rotation: 0.0,
      nonRotatedSize: const Size(400, 400),
    );
  }

  // ===== GEOCODING METHODS =====

  /// Geocode address to coordinates using Nominatim API
  static Future<LatLng?> geocodeAddress(String address) async {
    try {
      final encodedAddress = Uri.encodeComponent(address);
      final url =
          'https://nominatim.openstreetmap.org/search?q=$encodedAddress&format=json&limit=1&countrycodes=lk';

      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'MealMates/1.0 (com.mealmates.app)'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> results = json.decode(response.body);
        if (results.isNotEmpty) {
          final result = results.first;
          return LatLng(
            double.parse(result['lat']),
            double.parse(result['lon']),
          );
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Reverse geocode coordinates to address using Nominatim API
  static Future<String?> reverseGeocode(LatLng coordinates) async {
    try {
      final url =
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=${coordinates.latitude}&lon=${coordinates.longitude}&zoom=18&addressdetails=1';

      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'MealMates/1.0 (com.mealmates.app)'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> result = json.decode(response.body);
        final address = result['display_name'] as String?;
        return address;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ===== MARKER CREATION =====

  /// Create a user location marker
  static Marker createUserLocationMarker({
    required String markerId,
    required LatLng position,
  }) {
    return Marker(
      point: position,
      width: 40,
      height: 40,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.person, color: Colors.white, size: 20),
      ),
    );
  }

  /// Create a donation marker
  static Marker createDonationMarker({
    required String markerId,
    required LatLng position,
    required String title,
    required String snippet,
    required VoidCallback onTap,
  }) {
    return Marker(
      point: position,
      width: 50,
      height: 50,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(Icons.restaurant, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  /// Create a selected location marker
  static Marker createSelectedLocationMarker({
    required String markerId,
    required LatLng position,
  }) {
    return Marker(
      point: position,
      width: 50,
      height: 50,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.location_on, color: Colors.white, size: 24),
      ),
    );
  }

  // ===== VALIDATION METHODS =====

  /// Check if coordinates are within Sri Lanka bounds
  static bool isWithinSriLankaBounds(LatLng coordinates) {
    // Sri Lanka approximate bounds
    const double minLat = 5.9;
    const double maxLat = 9.8;
    const double minLon = 79.7;
    const double maxLon = 81.9;

    return coordinates.latitude >= minLat &&
        coordinates.latitude <= maxLat &&
        coordinates.longitude >= minLon &&
        coordinates.longitude <= maxLon;
  }

  /// Validate location coordinates
  static bool isValidLocation(LatLng coordinates) {
    return coordinates.latitude >= -90 &&
        coordinates.latitude <= 90 &&
        coordinates.longitude >= -180 &&
        coordinates.longitude <= 180 &&
        isWithinSriLankaBounds(coordinates);
  }
}
