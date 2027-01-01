import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

/// The language picked in the home page, or null to follow the device.
class AppLanguage extends ValueNotifier<Locale?> {
  AppLanguage() : super(null);

  // web/ads.js reads the same value, stored as "flutter.language".
  static const _key = 'language';

  /// The name of each language, in that language.
  static const names = {
    'it': 'Italiano',
    'en': 'English',
    'fr': 'Français',
    'es': 'Español',
    'de': 'Deutsch',
    'pt': 'Português',
  };

  /// The language in use, for code without a BuildContext.
  String get code => basicLocaleListResolution([
    ?value,
    ...WidgetsBinding.instance.platformDispatcher.locales,
  ], AppLocalizations.supportedLocales).languageCode;

  Future<void> load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(_key);
      if (names.containsKey(saved)) value = Locale(saved!);
    } on Object catch (error) {
      // Storage can be blocked by the browser: the app must start anyway.
      debugPrint('Language not loaded: $error');
    }
  }

  Future<void> select(String code) async {
    value = Locale(code);
    try {
      await (await SharedPreferences.getInstance()).setString(_key, code);
    } on Object catch (error) {
      debugPrint('Language not saved: $error');
    }
  }
}
