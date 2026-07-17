import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'app_config_storage.dart';
import 'storage_keys.dart';

class DeviceIdStorage {
  DeviceIdStorage(this._prefs);

  final SharedPreferences _prefs;
  static const _uuid = Uuid();

  Future<String> getOrCreateDeviceId() async {
    final existing = _prefs.getString(kStorageKeyDeviceId);
    if (existing != null && existing.isNotEmpty) return existing;
    final id = _uuid.v4();
    await _prefs.setString(kStorageKeyDeviceId, id);
    return id;
  }
}

Future<AppConfigStorage> createAppConfigStorage() async {
  final prefs = await SharedPreferences.getInstance();
  return AppConfigStorage(prefs);
}

Future<DeviceIdStorage> createDeviceIdStorage() async {
  final prefs = await SharedPreferences.getInstance();
  return DeviceIdStorage(prefs);
}
