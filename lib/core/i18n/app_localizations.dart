import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _namespaces = ['auth', 'blog', 'booking', 'common', 'home', 'service', 'shop'];

class AppLocalizations {
  AppLocalizations(this.locale, this._strings);

  final Locale locale;
  final Map<String, Map<String, dynamic>> _strings;

  static const supportedLocales = [Locale('vi'), Locale('en')];

  static Future<AppLocalizations> load(Locale locale) async {
    final lang = locale.languageCode;
    final merged = <String, Map<String, dynamic>>{};
    for (final ns in _namespaces) {
      final raw = await rootBundle.loadString('lib/core/i18n/$lang/$ns.json');
      merged[ns] = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    }
    return AppLocalizations(locale, merged);
  }

  String t(
    String namespace,
    String key, [
    Map<String, Object>? params,
  ]) {
    final value = _resolve(namespace, key);
    if (value == null) return '$namespace.$key';
    return _interpolate(value, params);
  }

  String? _resolve(String namespace, String key) {
    final root = _strings[namespace];
    if (root == null) return null;
    final parts = key.split('.');
    dynamic current = root;
    for (final part in parts) {
      if (current is! Map) return null;
      current = current[part];
    }
    return current is String ? current : null;
  }

  String _interpolate(String template, Map<String, Object>? params) {
    if (params == null || params.isEmpty) return template;
    var result = template;
    params.forEach((token, value) {
      result = result.replaceAll('{$token}', value.toString());
    });
    return result;
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales
          .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
