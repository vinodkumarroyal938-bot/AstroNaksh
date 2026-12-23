# Flutter app localization foundation

The Flutter application now has a persisted language preference for English, Hindi, Kannada and Telugu.

## Current behavior
- The preference is stored locally with `SharedPreferences` under `app_locale`.
- The selected locale is restored during app startup.
- Flutter Material, Widgets and Cupertino framework localization delegates are registered.
- The Settings > Appearance page provides a language selector in each of the four languages.
- English remains the fallback when the preference is missing or cannot be read.

## Translation status
This is the locale-selection foundation, not a completed translation of every screen. Many application labels and messages are currently hard-coded in English. They must be migrated into reviewed ARB resources and generated localization accessors in a follow-up pass. Do not describe the entire Flutter interface as translated until that work and its tests are complete.

## Next steps
1. Add reviewed `app_en.arb`, `app_hi.arb`, `app_kn.arb` and `app_te.arb` resources.
2. Configure Flutter's localization code generation and migrate shared navigation, dashboard and birth-input strings first.
3. Add locale persistence/widget tests and verify date/number formatting for all four locales.
4. Audit text expansion, font coverage and accessibility on Android and Web.
