import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  Locale _currentLocale = const Locale('en');

  Locale get currentLocale => _currentLocale;

  LanguageProvider() {
    _loadSavedLanguage();
  }

  void _loadSavedLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? languageCode = prefs.getString('language_code');
    if (languageCode != null) {
      _currentLocale = Locale(languageCode);
      notifyListeners();
    }
  }

  void changeLanguage(Locale type) async {
    if (_currentLocale == type) {
      return;
    }
    _currentLocale = type;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', type.languageCode);
    notifyListeners();
  }
}
