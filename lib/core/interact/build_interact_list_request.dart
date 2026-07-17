import 'interact_constants.dart';
import 'interact_local_storage.dart';
import 'interact_models.dart';

List<InteractListRequestItem> buildInteractListRequestItems(
  InteractLocalStorage storage,
  InteractListMode mode, {
  int maxItems = kInteractListMaxRequestItems,
}) {
  final cap = maxItems.clamp(1, kInteractListMaxRequestItems);
  if (mode == InteractListMode.liked) {
    return _buildLiked(storage, cap);
  }
  return _buildViewed(storage, cap);
}

List<InteractListRequestItem> _buildViewed(
  InteractLocalStorage storage,
  int cap,
) {
  final candidates = <({String id, String type, String recordedAt})>[
    ...storage.readBranchViewEntries().map(
          (e) => (id: e.id, type: 'branch', recordedAt: e.recordedAt),
        ),
    ...storage.readServiceViewEntries().map(
          (e) => (id: e.id, type: 'service', recordedAt: e.recordedAt),
        ),
  ];
  candidates.sort(
    (a, b) => DateTime.parse(b.recordedAt).compareTo(DateTime.parse(a.recordedAt)),
  );
  return [
    for (var i = 0; i < candidates.length && i < cap; i++)
      InteractListRequestItem(
        id: candidates[i].id,
        type: candidates[i].type,
        viTri: i + 1,
      ),
  ];
}

List<InteractListRequestItem> _buildLiked(
  InteractLocalStorage storage,
  int cap,
) {
  final branches = storage.readBranchLikeIds().reversed.toList();
  final services = storage.readServiceLikeMappingIds().reversed.toList();
  final merged = <({String id, String type})>[];
  final maxLen = branches.length > services.length ? branches.length : services.length;
  for (var i = 0; i < maxLen; i++) {
    if (i < branches.length) {
      merged.add((id: branches[i], type: 'branch'));
    }
    if (i < services.length) {
      merged.add((id: services[i], type: 'service'));
    }
  }
  return [
    for (var i = 0; i < merged.length && i < cap; i++)
      InteractListRequestItem(
        id: merged[i].id,
        type: merged[i].type,
        viTri: i + 1,
      ),
  ];
}
