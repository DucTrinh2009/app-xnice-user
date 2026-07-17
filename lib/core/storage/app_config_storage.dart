import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'storage_keys.dart';

class AppConfigStorage {
  AppConfigStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _langKey = 'lang';

  String getLang({String defaultLang = 'vi'}) {
    final raw = _prefs.getString(kStorageKeyONiceConfig);
    if (raw == null || raw.isEmpty) return defaultLang;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final lang = map[_langKey];
      if (lang == 'vi' || lang == 'en') return lang as String;
    } catch (_) {
      return defaultLang;
    }
    return defaultLang;
  }

  Future<void> setLang(String lang) async {
    Map<String, dynamic> existing = {};
    final raw = _prefs.getString(kStorageKeyONiceConfig);
    if (raw != null && raw.isNotEmpty) {
      try {
        existing = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {
        existing = {};
      }
    }
    existing[_langKey] = lang;
    await _prefs.setString(kStorageKeyONiceConfig, jsonEncode(existing));
  }

  bool getRegisterProfileSetupPending() =>
      _prefs.getBool(kStorageKeyRegisterProfilePending) ?? false;

  Future<void> setRegisterProfileSetupPending(bool value) =>
      _prefs.setBool(kStorageKeyRegisterProfilePending, value);
}
