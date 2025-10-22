import 'dart:math';
import 'package:url_launcher/url_launcher.dart';

class DeliveryService {
  // Uber delivery integration
  static Future<bool> openUberDelivery({
    required double pickupLat,
    required double pickupLon,
    required double dropoffLat,
    required double dropoffLon,
    String? pickupAddress,
    String? dropoffAddress,
  }) async {
    try {
      // Try to open Uber app directly first
      const String uberAppScheme = 'uber://';

      // Check if Uber app is installed
      if (await canLaunchUrl(Uri.parse(uberAppScheme))) {
        // Try to open with delivery-specific scheme
        final String uberDeliveryUrl = _buildUberDeliveryUrl(
          pickupLat: pickupLat,
          pickupLon: pickupLon,
          dropoffLat: dropoffLat,
          dropoffLon: dropoffLon,
          pickupAddress: pickupAddress,
          dropoffAddress: dropoffAddress,
        );

        return await launchUrl(
          Uri.parse(uberDeliveryUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        // Fallback to web version
        final String uberWebUrl = _buildUberWebUrl(
          pickupLat: pickupLat,
          pickupLon: pickupLon,
          dropoffLat: dropoffLat,
          dropoffLon: dropoffLon,
          pickupAddress: pickupAddress,
          dropoffAddress: dropoffAddress,
        );

        if (await canLaunchUrl(Uri.parse(uberWebUrl))) {
          return await launchUrl(
            Uri.parse(uberWebUrl),
            mode: LaunchMode.externalApplication,
          );
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // PickMe delivery integration
  static Future<bool> openPickMeDelivery({
    required double pickupLat,
    required double pickupLon,
    required double dropoffLat,
    required double dropoffLon,
    String? pickupAddress,
    String? dropoffAddress,
  }) async {
    try {
      // Try to open PickMe app directly first
      const String pickMeAppScheme = 'pickme://';

      // Check if PickMe app is installed
      if (await canLaunchUrl(Uri.parse(pickMeAppScheme))) {
        // Try to open with app-specific scheme
        final String pickMeAppUrl = _buildPickMeAppUrl(
          pickupLat: pickupLat,
          pickupLon: pickupLon,
          dropoffLat: dropoffLat,
          dropoffLon: dropoffLon,
          pickupAddress: pickupAddress,
          dropoffAddress: dropoffAddress,
        );

        return await launchUrl(
          Uri.parse(pickMeAppUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        // Fallback to web version
        final String pickMeWebUrl = _buildPickMeWebUrl(
          pickupLat: pickupLat,
          pickupLon: pickupLon,
          dropoffLat: dropoffLat,
          dropoffLon: dropoffLon,
          pickupAddress: pickupAddress,
          dropoffAddress: dropoffAddress,
        );

        if (await canLaunchUrl(Uri.parse(pickMeWebUrl))) {
          return await launchUrl(
            Uri.parse(pickMeWebUrl),
            mode: LaunchMode.externalApplication,
          );
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Build Uber app URL (for direct app opening)
  static String _buildUberDeliveryUrl({
    required double pickupLat,
    required double pickupLon,
    required double dropoffLat,
    required double dropoffLon,
    String? pickupAddress,
    String? dropoffAddress,
  }) {
    final String pickup = pickupAddress != null
        ? Uri.encodeComponent(pickupAddress)
        : '$pickupLat,$pickupLon';

    final String dropoff = dropoffAddress != null
        ? Uri.encodeComponent(dropoffAddress)
        : '$dropoffLat,$dropoffLon';

    return 'uber://delivery?'
        'pickup_latitude=$pickupLat'
        '&pickup_longitude=$pickupLon'
        '&pickup_address=$pickup'
        '&dropoff_latitude=$dropoffLat'
        '&dropoff_longitude=$dropoffLon'
        '&dropoff_address=$dropoff';
  }

  // Build Uber web URL (fallback)
  static String _buildUberWebUrl({
    required double pickupLat,
    required double pickupLon,
    required double dropoffLat,
    required double dropoffLon,
    String? pickupAddress,
    String? dropoffAddress,
  }) {
    final String pickup = pickupAddress != null
        ? Uri.encodeComponent(pickupAddress)
        : '$pickupLat,$pickupLon';

    final String dropoff = dropoffAddress != null
        ? Uri.encodeComponent(dropoffAddress)
        : '$dropoffLat,$dropoffLon';

    return 'https://m.uber.com/ul/?action=setPickup'
        '&pickup[latitude]=$pickupLat'
        '&pickup[longitude]=$pickupLon'
        '&pickup[formatted_address]=$pickup'
        '&dropoff[latitude]=$dropoffLat'
        '&dropoff[longitude]=$dropoffLon'
        '&dropoff[formatted_address]=$dropoff'
        '&product_id=a1111c8c-c720-46c3-8534-2fcdd730049d'; // Uber delivery product ID
  }

  // Build PickMe app URL (for direct app opening)
  static String _buildPickMeAppUrl({
    required double pickupLat,
    required double pickupLon,
    required double dropoffLat,
    required double dropoffLon,
    String? pickupAddress,
    String? dropoffAddress,
  }) {
    final String pickup = pickupAddress != null
        ? Uri.encodeComponent(pickupAddress)
        : '$pickupLat,$pickupLon';

    final String dropoff = dropoffAddress != null
        ? Uri.encodeComponent(dropoffAddress)
        : '$dropoffLat,$dropoffLon';

    return 'pickme://delivery?'
        'pickup_lat=$pickupLat'
        '&pickup_lon=$pickupLon'
        '&pickup_address=$pickup'
        '&dropoff_lat=$dropoffLat'
        '&dropoff_lon=$dropoffLon'
        '&dropoff_address=$dropoff';
  }

  // Build PickMe web URL (fallback)
  static String _buildPickMeWebUrl({
    required double pickupLat,
    required double pickupLon,
    required double dropoffLat,
    required double dropoffLon,
    String? pickupAddress,
    String? dropoffAddress,
  }) {
    final String pickup = pickupAddress != null
        ? Uri.encodeComponent(pickupAddress)
        : '$pickupLat,$pickupLon';

    final String dropoff = dropoffAddress != null
        ? Uri.encodeComponent(dropoffAddress)
        : '$dropoffLat,$dropoffLon';

    return 'https://pickme.lk/delivery'
        '?pickup_lat=$pickupLat'
        '&pickup_lon=$pickupLon'
        '&pickup_address=$pickup'
        '&dropoff_lat=$dropoffLat'
        '&dropoff_lon=$dropoffLon'
        '&dropoff_address=$dropoff';
  }

  // Open delivery options dialog
  static Future<String?> showDeliveryOptions({
    required double pickupLat,
    required double pickupLon,
    required double dropoffLat,
    required double dropoffLon,
    String? pickupAddress,
    String? dropoffAddress,
  }) async {
    // This would typically show a dialog with delivery options
    // For now, return the available options
    return 'uber'; // or 'pickme'
  }

  // Get delivery estimate
  static Future<Map<String, dynamic>?> getDeliveryEstimate({
    required double pickupLat,
    required double pickupLon,
    required double dropoffLat,
    required double dropoffLon,
    String provider = 'uber',
  }) async {
    try {
      // This would typically make API calls to get delivery estimates
      // For now, return mock data
      final distance = _calculateDistance(
        pickupLat,
        pickupLon,
        dropoffLat,
        dropoffLon,
      );

      if (provider == 'uber') {
        return {
          'provider': 'Uber',
          'estimatedTime': '15-25 min',
          'estimatedCost': '\$${(distance * 2.5).toStringAsFixed(2)}',
          'distance': '${distance.toStringAsFixed(1)} km',
        };
      } else if (provider == 'pickme') {
        return {
          'provider': 'PickMe',
          'estimatedTime': '20-30 min',
          'estimatedCost': 'LKR ${(distance * 150).round()}',
          'distance': '${distance.toStringAsFixed(1)} km',
        };
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Calculate distance between two points
  static double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    // Convert degrees to radians
    final double lat1Rad = lat1 * (pi / 180);
    final double lon1Rad = lon1 * (pi / 180);
    final double lat2Rad = lat2 * (pi / 180);
    final double lon2Rad = lon2 * (pi / 180);

    // Haversine formula
    final double dLat = lat2Rad - lat1Rad;
    final double dLon = lon2Rad - lon1Rad;

    final double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(dLon / 2) * sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  // Check if delivery apps are available
  static Future<Map<String, bool>> checkDeliveryAppAvailability() async {
    try {
      // Check for Uber app
      const String uberAppScheme = 'uber://';
      final uberAppAvailable = await canLaunchUrl(Uri.parse(uberAppScheme));

      // Check for PickMe app
      const String pickMeAppScheme = 'pickme://';
      final pickMeAppAvailable = await canLaunchUrl(Uri.parse(pickMeAppScheme));

      // If apps are not available, check web fallbacks
      final uberWebAvailable =
          uberAppAvailable ||
          await canLaunchUrl(Uri.parse('https://m.uber.com'));
      final pickMeWebAvailable =
          pickMeAppAvailable ||
          await canLaunchUrl(Uri.parse('https://pickme.lk'));

      return {
        'uber': uberWebAvailable,
        'pickme': pickMeWebAvailable,
        'uber_app': uberAppAvailable,
        'pickme_app': pickMeAppAvailable,
      };
    } catch (e) {
      return {
        'uber': false,
        'pickme': false,
        'uber_app': false,
        'pickme_app': false,
      };
    }
  }
}
