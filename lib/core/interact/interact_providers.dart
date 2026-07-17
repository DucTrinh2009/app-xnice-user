import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_dependencies.dart';
import 'interact_api_service.dart';
import 'interact_local_storage.dart';

final interactLocalStorageProvider =
    FutureProvider<InteractLocalStorage>((ref) async {
  return InteractLocalStorage.create();
});

final interactApiServiceProvider = FutureProvider<InteractApiService>((ref) async {
  final client = await ref.watch(apiClientProvider.future);
  return InteractApiService(client.dio);
});
