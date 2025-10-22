import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/donation_model.dart';
import '../models/advertisement_model.dart';
import '../config/sri_lanka_constants.dart';

class SocialSharingService {
  /// Share a donation to social media platforms
  static Future<void> shareDonation(DonationModel donation) async {
    final shareText = _generateDonationShareText(donation);
    final shareSubject = '🍽️ Food Donation Available - MealMates';

    try {
      await Share.share(shareText, subject: shareSubject);
    } catch (e) {
      rethrow;
    }
  }

  /// Share an advertisement to social media platforms
  static Future<void> shareAdvertisement(
    AdvertisementModel advertisement,
  ) async {
    final shareText = _generateAdvertisementShareText(advertisement);
    final shareSubject = '📢 Special Food Offer - MealMates';

    try {
      await Share.share(shareText, subject: shareSubject);
    } catch (e) {
      rethrow;
    }
  }

  /// Share user's impact/achievement
  static Future<void> shareImpact({
    required String userName,
    required int donationsCount,
    required int peopleHelped,
    required double moneySaved,
  }) async {
    final shareText = _generateImpactShareText(
      userName: userName,
      donationsCount: donationsCount,
      peopleHelped: peopleHelped,
      moneySaved: moneySaved,
    );
    final shareSubject = '🌟 Making a Difference with MealMates';

    try {
      await Share.share(shareText, subject: shareSubject);
    } catch (e) {
      rethrow;
    }
  }

  /// Share app promotion
  static Future<void> shareApp() async {
    const shareText = '''
🍽️ Join me on MealMates - Sri Lanka's food donation platform!

✨ Connect with your community
🤝 Reduce food waste
💚 Help those in need
📍 Find food donations near you

Download MealMates now and make a difference in your community!

#MealMates #FoodDonation #SriLanka #Community #FoodWaste #HelpingHands
''';

    const shareSubject = '🍽️ Join MealMates - Food Donation Platform';

    try {
      await Share.share(shareText, subject: shareSubject);
    } catch (e) {
      rethrow;
    }
  }

  /// Share to specific social media platform
  static Future<void> shareToPlatform({
    required String platform,
    required String text,
    String? subject,
  }) async {
    String url = '';

    switch (platform.toLowerCase()) {
      case 'facebook':
        url =
            'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(text)}';
        break;
      case 'twitter':
        url =
            'https://twitter.com/intent/tweet?text=${Uri.encodeComponent(text)}';
        break;
      case 'whatsapp':
        url = 'whatsapp://send?text=${Uri.encodeComponent(text)}';
        break;
      case 'instagram':
        // Instagram doesn't support direct text sharing, fallback to general share
        await Share.share(text, subject: subject);
        return;
      case 'linkedin':
        url =
            'https://www.linkedin.com/sharing/share-offsite/?url=${Uri.encodeComponent(text)}';
        break;
      default:
        // Fallback to general share
        await Share.share(text, subject: subject);
        return;
    }

    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to general share if platform app not available
        await Share.share(text, subject: subject);
      }
    } catch (e) {
      // Fallback to general share
      await Share.share(text, subject: subject);
    }
  }

  /// Generate donation share text
  static String _generateDonationShareText(DonationModel donation) {
    final location = donation.pickupLocation;
    final expiryDate = donation.expiryDate;
    final formattedDate =
        '${expiryDate.day}/${expiryDate.month}/${expiryDate.year}';

    return '''
🍽️ Fresh Food Available for Donation!

📍 Location: $location
🍎 Food: ${donation.foodName}
📦 Quantity: ${donation.quantity} ${donation.quantityType}
⏰ Expires: $formattedDate
👤 Donor: ${donation.donorName}

${donation.description.isNotEmpty ? '📝 Description: ${donation.description}' : ''}

🤝 Help reduce food waste and support your community!
Download MealMates to find more food donations near you.

#MealMates #FoodDonation #SriLanka #Community #FoodWaste #HelpingHands #${donation.category?.replaceAll(' ', '')}
''';
  }

  /// Generate advertisement share text
  static String _generateAdvertisementShareText(
    AdvertisementModel advertisement,
  ) {
    final location = advertisement.location;
    final price =
        '${SriLankaConstants.currencySymbol}${advertisement.price.toStringAsFixed(0)}';

    return '''
📢 Special Food Offer Available!

📍 Location: $location
🍽️ ${advertisement.title}
💰 Price: $price
📦 Category: ${advertisement.category}
👤 Business: ${advertisement.businessName ?? 'Local Business'}

${advertisement.description.isNotEmpty ? '📝 Description: ${advertisement.description}' : ''}

🛒 Great deals on quality food!
Download MealMates to discover more local food offers.

#MealMates #FoodOffers #SriLanka #LocalBusiness #FoodDeals #Community #${advertisement.category.replaceAll(' ', '')}
''';
  }

  /// Generate impact share text
  static String _generateImpactShareText({
    required String userName,
    required int donationsCount,
    required int peopleHelped,
    required double moneySaved,
  }) {
    final moneyText =
        '${SriLankaConstants.currencySymbol}${moneySaved.toStringAsFixed(0)}';

    return '''
🌟 Proud to be making a difference with MealMates!

👤 I'm $userName
🍽️ Donations Made: $donationsCount
👥 People Helped: $peopleHelped
💰 Money Saved for Recipients: $moneyText

🤝 Join me in reducing food waste and helping our community!
Download MealMates and start making a difference today.

#MealMates #MakingADifference #FoodDonation #SriLanka #Community #HelpingHands #Impact
''';
  }

  /// Get available sharing platforms
  static List<Map<String, String>> getAvailablePlatforms() {
    return [
      {'name': 'WhatsApp', 'icon': '📱', 'color': '#25D366'},
      {'name': 'Facebook', 'icon': '📘', 'color': '#1877F2'},
      {'name': 'Twitter', 'icon': '🐦', 'color': '#1DA1F2'},
      {'name': 'Instagram', 'icon': '📷', 'color': '#E4405F'},
      {'name': 'LinkedIn', 'icon': '💼', 'color': '#0077B5'},
      {'name': 'More', 'icon': '📤', 'color': '#666666'},
    ];
  }
}
