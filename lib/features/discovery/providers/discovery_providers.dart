import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_dependencies.dart';
import '../../branch/models/branch_list_models.dart';
import '../../branch/services/branch_api_service.dart';
import '../../location/models/province_models.dart';
import '../../location/services/location_api_service.dart';
import '../../search/services/search_api_service.dart';
import '../../search/storage/onice_search_storage.dart';
import '../../service/services/service_api_service.dart';

final oniceSearchStorageProvider = FutureProvider<OniceSearchStorage>((ref) async {
  return createOniceSearchStorage();
});

final locationApiServiceProvider = FutureProvider<LocationApiService>((ref) async {
  final client = await ref.watch(apiClientProvider.future);
  return LocationApiService(client.dio);
});

final branchApiServiceProvider = FutureProvider<BranchApiService>((ref) async {
  final client = await ref.watch(apiClientProvider.future);
  return BranchApiService(client.dio);
});

final serviceApiServiceProvider = FutureProvider<ServiceApiService>((ref) async {
  final client = await ref.watch(apiClientProvider.future);
  return ServiceApiService(client.dio);
});

final searchApiServiceProvider = FutureProvider<SearchApiService>((ref) async {
  final client = await ref.watch(apiClientProvider.future);
  return SearchApiService(client.dio);
});

final provinceListProvider = FutureProvider<List<ProvinceListItem>>((ref) async {
  final api = await ref.watch(locationApiServiceProvider.future);
  return api.listProvinces();
});

final selectedProvinceProvider =
    AsyncNotifierProvider<SelectedProvinceNotifier, ProvinceListItem?>(
  SelectedProvinceNotifier.new,
);

/// Set by home hero picker before navigating to `/service`.
final heroServiceGroupFilterProvider = StateProvider<String?>((ref) => null);

class SelectedProvinceNotifier extends AsyncNotifier<ProvinceListItem?> {
  @override
  Future<ProvinceListItem?> build() async {
    final storage = await ref.watch(oniceSearchStorageProvider.future);
    final stored = storage.getProvince();
    if (stored == null) return null;
    return ProvinceListItem(
      id: stored.id,
      countryId: stored.countryId,
      code: stored.code,
      name: stored.name,
      slug: stored.slug,
      adminUnitType: stored.adminUnitType,
      regionLabel: stored.regionLabel,
    );
  }

  Future<void> select(ProvinceListItem province) async {
    final storage = await ref.read(oniceSearchStorageProvider.future);
    await storage.setProvince(
      StoredSearchProvince(
        id: province.id,
        countryId: province.countryId,
        code: province.code,
        name: province.name,
        slug: province.slug,
        adminUnitType: province.adminUnitType,
        regionLabel: province.regionLabel,
        selectedAt: DateTime.now().toIso8601String(),
      ),
    );
    state = AsyncData(province);
    ref.invalidate(homeBranchListProvider);
  }

  Future<void> clear() async {
    final storage = await ref.read(oniceSearchStorageProvider.future);
    await storage.clearProvince();
    state = const AsyncData(null);
    ref.invalidate(homeBranchListProvider);
  }
}

final homeBranchListProvider =
    FutureProvider.autoDispose<BranchListResult>((ref) async {
  final api = await ref.watch(branchApiServiceProvider.future);
  final province = await ref.watch(selectedProvinceProvider.future);
  return api.listBranches(
    provinceId: province?.id,
    pageSize: 6,
    sortBy: 'views',
  );
});
