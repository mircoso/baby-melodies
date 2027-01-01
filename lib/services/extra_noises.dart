import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the optional noises the user added, by file name.
abstract final class ExtraNoises {
  static const _key = 'extraNoises';

  // Storage can be blocked by the browser: the app must work anyway.
  static Future<Set<String>> load() async {
    try {
      return {...?(await SharedPreferences.getInstance()).getStringList(_key)};
    } on Object catch (error) {
      debugPrint('Noises not loaded: $error');
      return {};
    }
  }

  static Future<void> save(Set<String> fileNames) async {
    try {
      await (await SharedPreferences.getInstance()).setStringList(_key, [...fileNames]);
    } on Object catch (error) {
      debugPrint('Noises not saved: $error');
    }
  }
}
