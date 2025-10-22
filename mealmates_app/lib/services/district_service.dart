import '../config/sri_lanka_constants.dart';

class DistrictService {
  // Extract district from address string
  static String? extractDistrictFromAddress(String? address) {
    if (address == null || address.isEmpty) {
      return null;
    }

    final addressLower = address.toLowerCase();

    // Check for exact district matches first
    for (final district in SriLankaConstants.districts) {
      if (addressLower.contains(district.toLowerCase())) {
        return district;
      }
    }

    // Check for major cities and map them to districts
    for (final entry in SriLankaConstants.cityToDistrict.entries) {
      if (addressLower.contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }

    return null;
  }

  // Match two districts (case-insensitive)
  static bool districtsMatch(String? district1, String? district2) {
    if (district1 == null || district2 == null) {
      return false;
    }

    return district1.toLowerCase().trim() == district2.toLowerCase().trim();
  }

  // Get district from user location
  static String? getUserDistrict(String? userAddress, String? userDistrict) {
    // Use explicit district field first
    if (userDistrict != null && userDistrict.isNotEmpty) {
      return userDistrict;
    }

    // Fallback to extracting from address
    return extractDistrictFromAddress(userAddress);
  }

  // Get district from donation location
  static String? getDonationDistrict(
    String? donationDistrict,
    String? pickupLocation,
  ) {
    // Use explicit district field first
    if (donationDistrict != null && donationDistrict.isNotEmpty) {
      return donationDistrict;
    }

    // Fallback to extracting from pickup location
    return extractDistrictFromAddress(pickupLocation);
  }

  // Check if donation is in the same district as user
  static bool isDonationInSameDistrict(
    String? userAddress,
    String? userDistrict,
    String? donationDistrict,
    String? donationPickupLocation,
  ) {
    final finalUserDistrict = getUserDistrict(userAddress, userDistrict);
    final finalDonationDistrict = getDonationDistrict(
      donationDistrict,
      donationPickupLocation,
    );

    return districtsMatch(finalUserDistrict, finalDonationDistrict);
  }
}
