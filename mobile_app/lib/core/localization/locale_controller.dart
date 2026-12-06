import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central controller for managing and persisting app-wide localization state.
class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();

  static const String _prefKey = 'selected_language_code';

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ta'),
    Locale('hi'),
    Locale('te'),
  ];

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  String get languageCode => _locale.languageCode;

  /// Human-friendly display label for each supported language.
  static String getLanguageName(String code) {
    switch (code) {
      case 'ta':
        return 'தமிழ் (Tamil)';
      case 'hi':
        return 'हिंदी (Hindi)';
      case 'te':
        return 'తెలుగు (Telugu)';
      case 'en':
      default:
        return 'English';
    }
  }

  /// Initialize and load saved language code from SharedPreferences.
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_prefKey);
      if (savedCode != null && isSupported(savedCode)) {
        _locale = Locale(savedCode);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('LocaleController initialization error: $e');
    }
  }

  /// Change active locale and persist to SharedPreferences.
  Future<void> setLocale(Locale newLocale) async {
    if (!isSupported(newLocale.languageCode)) return;
    if (_locale == newLocale) return;

    _locale = newLocale;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, newLocale.languageCode);
    } catch (e) {
      debugPrint('Failed to save preferred locale: $e');
    }
  }

  /// Change active locale by language code ('en', 'ta', 'hi', 'te').
  Future<void> setLanguageCode(String code) async {
    await setLocale(Locale(code));
  }

  /// Checks if a language code is supported by LeafLens.
  static bool isSupported(String code) {
    return supportedLocales.any((loc) => loc.languageCode == code);
  }
}
