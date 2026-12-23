import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's preferred app locale independently from chart settings.
class AppLocaleController {
  AppLocaleController._();

  static const String _preferenceKey = 'app_locale';
  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('hi', 'IN'),
    Locale('kn', 'IN'),
    Locale('te', 'IN'),
  ];

  static final ValueNotifier<Locale> locale =
      ValueNotifier<Locale>(supportedLocales.first);

  static Future<void> initialize() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final languageCode = preferences.getString(_preferenceKey);
      final match = supportedLocales.where(
        (candidate) => candidate.languageCode == languageCode,
      );
      if (match.isNotEmpty) locale.value = match.first;
    } catch (_) {
      // Keep English as a safe fallback if preferences are unavailable.
    }
  }

  static Future<void> setLocale(Locale next) async {
    if (!supportedLocales.any(
      (candidate) => candidate.languageCode == next.languageCode,
    )) {
      throw ArgumentError.value(next, 'next', 'Unsupported app locale');
    }

    final selected = supportedLocales.firstWhere(
      (candidate) => candidate.languageCode == next.languageCode,
    );
    locale.value = selected;

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey, selected.languageCode);
  }
}
