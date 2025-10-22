import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  Locale _currentLocale = const Locale('en');
  String _currentLanguageCode = 'en';

  LanguageProvider() {
    _loadPreferredLanguage();
  }

  Locale get currentLocale => _currentLocale;
  String get currentLanguageCode => _currentLanguageCode;

  static const List<Locale> supportedLocales = [
    Locale('en', ''), // English
    Locale('si', ''), // Sinhala
    Locale('ta', ''), // Tamil
  ];

  Future<void> _loadPreferredLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? langCode = prefs.getString('preferredLanguage');
    if (langCode != null) {
      _currentLocale = Locale(langCode);
      _currentLanguageCode = langCode;
    } else {
      _currentLocale = const Locale('en');
      _currentLanguageCode = 'en';
    }
    notifyListeners();
  }

  Future<void> changeLanguage(String languageCode) async {
    if (_currentLanguageCode == languageCode) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('preferredLanguage', languageCode);
    _currentLocale = Locale(languageCode);
    _currentLanguageCode = languageCode;
    notifyListeners();
  }

  String getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'si':
        return 'සිංහල (Sinhala)';
      case 'ta':
        return 'தமிழ் (Tamil)';
      default:
        return 'English';
    }
  }
}
