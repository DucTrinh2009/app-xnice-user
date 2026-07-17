import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/app_config_storage.dart';
import '../storage/device_id_storage.dart';

final appConfigStorageProvider = FutureProvider<AppConfigStorage>((ref) async {
  return createAppConfigStorage();
});

final deviceIdStorageProvider = FutureProvider<DeviceIdStorage>((ref) async {
  return createDeviceIdStorage();
});

final localeProvider =
    AsyncNotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

class LocaleNotifier extends AsyncNotifier<Locale> {
  @override
  Future<Locale> build() async {
    final config = await ref.watch(appConfigStorageProvider.future);
    final lang = config.getLang();
    return Locale(lang);
  }

  Future<void> setLocale(Locale locale) async {
    final config = await ref.read(appConfigStorageProvider.future);
    await config.setLang(locale.languageCode);
    state = AsyncData(locale);
  }
}

/// LocaleSwitcher helper — pass `'vi'` or `'en'`.
Future<void> switchLocale(WidgetRef ref, String lang) async {
  await ref.read(localeProvider.notifier).setLocale(Locale(lang));
}
