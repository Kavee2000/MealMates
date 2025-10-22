// Sri Lankan specific constants and data for MealMates app

class SriLankaConstants {
  // Currency
  static const String currencyCode = 'LKR';
  static const String currencySymbol = 'Rs.';

  // Phone number format
  static const String countryCode = '+94';
  static const String phoneNumberPattern = r'^\+94[0-9]{9}$';

  // Major cities in Sri Lanka
  static const List<String> majorCities = [
    'Colombo',
    'Kandy',
    'Galle',
    'Jaffna',
    'Anuradhapura',
    'Kurunegala',
    'Negombo',
    'Ratnapura',
    'Trincomalee',
    'Batticaloa',
    'Matara',
    'Kalutara',
    'Chilaw',
    'Kuliyapitiya',
    'Vavuniya',
    'Mannar',
    'Point Pedro',
    'Hatton',
    'Nuwara Eliya',
    'Bandarawela',
  ];

  // Provinces
  static const List<String> provinces = [
    'Western Province',
    'Central Province',
    'Southern Province',
    'Northern Province',
    'Eastern Province',
    'North Western Province',
    'North Central Province',
    'Uva Province',
    'Sabaragamuwa Province',
  ];

  // Common Sinhala names for examples
  static const List<String> sinhalaNames = [
    'කමල් පෙරේරා',
    'නිරෝෂා සිල්වා',
    'රවින්ද්‍ර ජයවර්ධන',
    'සුනිතා වික්‍රමසිංහ',
    'අමිල ගුණවර්ධන',
    'ප්‍රියංගි මෙන්ඩිස්',
    'දිනේෂ් කරුණාරත්න',
    'සංජනී රණසිංහ',
    'චමින්ද රාජපක්ෂ',
    'අනුෂා ජයසූරිය',
  ];

  // Common Tamil names for examples
  static const List<String> tamilNames = [
    'கமல் பெரேரா',
    'நிரோஷா சில்வா',
    'ரவீந்திர ஜெயவர்தன',
    'சுனிதா விக்கிரமசிங்க',
    'அமில குணவர்தன',
    'பிரியங்கி மெண்டிஸ்',
    'தினேஷ் கருணாரத்ன',
    'சஞ்சனி ரணசிங்க',
    'சமிந்த ராஜபக்ஷ',
    'அனுஷா ஜெயசூரிய',
  ];

  // Districts in Sri Lanka (25 districts)
  static const List<String> districts = [
    'Colombo',
    'Gampaha',
    'Kalutara',
    'Kandy',
    'Matale',
    'Nuwara Eliya',
    'Galle',
    'Matara',
    'Hambantota',
    'Jaffna',
    'Kilinochchi',
    'Mannar',
    'Vavuniya',
    'Mullaitivu',
    'Batticaloa',
    'Ampara',
    'Trincomalee',
    'Kurunegala',
    'Puttalam',
    'Anuradhapura',
    'Polonnaruwa',
    'Badulla',
    'Moneragala',
    'Ratnapura',
    'Kegalle',
  ];

  // Map major cities to their districts
  static const Map<String, String> cityToDistrict = {
    // Western Province
    'Colombo': 'Colombo',
    'Dehiwala': 'Colombo',
    'Mount Lavinia': 'Colombo',
    'Sri Jayawardenepura Kotte': 'Colombo',
    'Kotte': 'Colombo',
    'Moratuwa': 'Colombo',
    'Kesbewa': 'Colombo',
    'Maharagama': 'Colombo',
    'Homagama': 'Colombo',
    'Kaduwela': 'Colombo',
    'Gampaha': 'Gampaha',
    'Negombo': 'Gampaha',
    'Katunayake': 'Gampaha',
    'Ja-Ela': 'Gampaha',
    'Wattala': 'Gampaha',
    'Minuwangoda': 'Gampaha',
    'Kalutara': 'Kalutara',
    'Panadura': 'Kalutara',
    'Horana': 'Kalutara',
    'Beruwala': 'Kalutara',
    'Aluthgama': 'Kalutara',

    // Central Province
    'Kandy': 'Kandy',
    'Peradeniya': 'Kandy',
    'Gampola': 'Kandy',
    'Nawalapitiya': 'Kandy',
    'Matale': 'Matale',
    'Dambulla': 'Matale',
    'Nuwara Eliya': 'Nuwara Eliya',
    'Hatton': 'Nuwara Eliya',
    'Talawakele': 'Nuwara Eliya',

    // Southern Province
    'Galle': 'Galle',
    'Hikkaduwa': 'Galle',
    'Ambalangoda': 'Galle',
    'Bentota': 'Galle',
    'Matara': 'Matara',
    'Weligama': 'Matara',
    'Mirissa': 'Matara',
    'Hambantota': 'Hambantota',
    'Tangalle': 'Hambantota',

    // Northern Province
    'Jaffna': 'Jaffna',
    'Point Pedro': 'Jaffna',
    'Chavakachcheri': 'Jaffna',
    'Kilinochchi': 'Kilinochchi',
    'Mannar': 'Mannar',
    'Vavuniya': 'Vavuniya',
    'Mullaitivu': 'Mullaitivu',

    // Eastern Province
    'Batticaloa': 'Batticaloa',
    'Ampara': 'Ampara',
    'Kalmunai': 'Ampara',
    'Trincomalee': 'Trincomalee',

    // North Western Province
    'Kurunegala': 'Kurunegala',
    'Kuliyapitiya': 'Kurunegala',
    'Puttalam': 'Puttalam',
    'Chilaw': 'Puttalam',

    // North Central Province
    'Anuradhapura': 'Anuradhapura',
    'Polonnaruwa': 'Polonnaruwa',

    // Uva Province
    'Badulla': 'Badulla',
    'Bandarawela': 'Badulla',
    'Ella': 'Badulla',
    'Haputale': 'Badulla',
    'Moneragala': 'Moneragala',
    'Wellawaya': 'Moneragala',

    // Sabaragamuwa Province
    'Ratnapura': 'Ratnapura',
    'Embilipitiya': 'Ratnapura',
    'Kegalle': 'Kegalle',
    'Mawanella': 'Kegalle',
  };

  // Food categories popular in Sri Lanka
  static const List<String> sriLankanFoodCategories = [
    'Fresh Produce',
    'Packaged Food',
    'Cooked Meals',
    'Beverages',
    'Bakery Items',
    'Others',
  ];
}
