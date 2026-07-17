import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/models/auth_models.dart';
import 'storage_keys.dart';

class CustomerSessionStorage {
  CustomerSessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) =>
      _storage.write(key: kSecureKeyCustomerToken, value: token);

  Future<String?> getToken() => _storage.read(key: kSecureKeyCustomerToken);

  Future<void> saveSession(CustomerAuthLoginResult session) async {
    final withCache = session.copyWith(cachedAt: DateTime.now());
    await saveToken(withCache.accessToken);
    await _storage.write(
      key: kSecureKeyCustomerSession,
      value: jsonEncode(withCache.toJson()),
    );
  }

  Future<CustomerAuthLoginResult?> loadSession() async {
    final raw = await _storage.read(key: kSecureKeyCustomerSession);
    if (raw == null || raw.isEmpty) return null;
    try {
      final session = CustomerAuthLoginResult.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      if (session.isExpired) return null;
      return session;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearToken() async {
    await _storage.delete(key: kSecureKeyCustomerToken);
    await _storage.delete(key: kSecureKeyCustomerSession);
  }
}
