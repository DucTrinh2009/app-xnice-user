import '../storage/device_id_storage.dart';
import 'api_client.dart';

Future<ApiClient> createApiClient({
  required String lang,
  DeviceIdStorage? deviceIdStorage,
}) async {
  final storage = deviceIdStorage ?? await createDeviceIdStorage();
  return ApiClient(
    lang: lang,
    deviceIdProvider: storage.getOrCreateDeviceId,
  );
}
