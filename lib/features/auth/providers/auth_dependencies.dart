import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/http/api_client.dart';
import '../../../core/http/api_client_factory.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/storage/customer_session_storage.dart';
import '../services/auth_api_service.dart';

final customerSessionStorageProvider = Provider<CustomerSessionStorage>((ref) {
  return CustomerSessionStorage();
});

final apiClientProvider = FutureProvider<ApiClient>((ref) async {
  final locale = await ref.watch(localeProvider.future);
  final deviceStorage = await ref.watch(deviceIdStorageProvider.future);
  return createApiClient(
    lang: locale.languageCode,
    deviceIdStorage: deviceStorage,
  );
});

final authApiServiceProvider = FutureProvider<AuthApiService>((ref) async {
  final client = await ref.watch(apiClientProvider.future);
  final sessionStorage = ref.watch(customerSessionStorageProvider);
  return AuthApiService(dio: client.dio, sessionStorage: sessionStorage);
});
