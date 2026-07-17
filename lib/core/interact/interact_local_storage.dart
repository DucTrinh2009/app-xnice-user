import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'interact_constants.dart';

const _storageKey = 'onice-interact';

class InteractViewEntry {
  const InteractViewEntry({required this.id, required this.recordedAt});

  final String id;
  final String recordedAt;
}

/// Client-side dedupe for branch/service interact (parity Web `onice-interact`).
class InteractLocalStorage {
  InteractLocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static Future<InteractLocalStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return InteractLocalStorage(prefs);
  }

  Map<String, dynamic> _readRoot() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final parsed = jsonDecode(raw);
      if (parsed is Map<String, dynamic>) return parsed;
    } catch (_) {}
    return {};
  }

  void _writeRoot(Map<String, dynamic> root) {
    _prefs.setString(_storageKey, jsonEncode(root));
  }

  Map<String, dynamic> _branchPayload(Map<String, dynamic> root) {
    final branch = root['branch'];
    if (branch is Map<String, dynamic>) return branch;
    return {};
  }

  Map<String, dynamic> _servicesPayload(Map<String, dynamic> root) {
    final services = root['services'];
    if (services is Map<String, dynamic>) return services;
    return {};
  }

  List<String> _readStringList(dynamic raw) {
    if (raw is! List) return [];
    return raw.whereType<String>().map((e) => e.trim().toLowerCase()).toList();
  }

  List<InteractViewEntry> _readViewEntries(dynamic raw) {
    if (raw is! List) return [];
    final entries = <InteractViewEntry>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final id = item['branchId'] ?? item['mappingId'];
      final recordedAt = item['recordedAt'];
      if (id is String && recordedAt is String) {
        entries.add(
          InteractViewEntry(
            id: id.trim().toLowerCase(),
            recordedAt: recordedAt,
          ),
        );
      }
    }
    return entries;
  }

  List<String> readBranchLikeIds() {
    final branch = _branchPayload(_readRoot());
    return _readStringList(branch['like']);
  }

  List<InteractViewEntry> readBranchViewEntries() {
    final branch = _branchPayload(_readRoot());
    return _pruneViewEntries(_readViewEntries(branch['view']));
  }

  List<String> readServiceLikeMappingIds() {
    final services = _servicesPayload(_readRoot());
    return _readStringList(services['like']);
  }

  List<InteractViewEntry> readServiceViewEntries() {
    final services = _servicesPayload(_readRoot());
    final entries = <InteractViewEntry>[];
    final raw = services['view'];
    if (raw is List) {
      for (final item in raw) {
        if (item is! Map) continue;
        final id = item['mappingId'];
        final recordedAt = item['recordedAt'];
        if (id is String && recordedAt is String) {
          entries.add(
            InteractViewEntry(
              id: id.trim().toLowerCase(),
              recordedAt: recordedAt,
            ),
          );
        }
      }
    }
    return _pruneViewEntries(entries);
  }

  bool hasLikedService(String mappingId) {
    final id = mappingId.trim().toLowerCase();
    return readServiceLikeMappingIds().contains(id);
  }

  bool hasRecentViewService(String mappingId) {
    final id = mappingId.trim().toLowerCase();
    return readServiceViewEntries().any((e) => e.id == id);
  }

  bool hasLikedBranch(String branchId) {
    final id = branchId.trim().toLowerCase();
    return readBranchLikeIds().contains(id);
  }

  bool hasRecentViewBranch(String branchId) {
    final id = branchId.trim().toLowerCase();
    return readBranchViewEntries().any((e) => e.id == id);
  }

  void rememberLikedBranch(String branchId) {
    final id = branchId.trim().toLowerCase();
    final root = _readRoot();
    final branch = Map<String, dynamic>.from(_branchPayload(root));
    final likes = _readStringList(branch['like']);
    if (!likes.contains(id)) likes.add(id);
    branch['like'] = likes;
    root['branch'] = branch;
    _writeRoot(root);
  }

  void rememberViewedBranch(String branchId) {
    final id = branchId.trim().toLowerCase();
    final root = _readRoot();
    final branch = Map<String, dynamic>.from(_branchPayload(root));
    final kept = readBranchViewEntries().where((e) => e.id != id).toList();
    kept.add(
      InteractViewEntry(id: id, recordedAt: DateTime.now().toUtc().toIso8601String()),
    );
    branch['view'] = kept
        .map((e) => {'branchId': e.id, 'recordedAt': e.recordedAt})
        .toList();
    root['branch'] = branch;
    _writeRoot(root);
  }

  void rememberLikedService(String mappingId) {
    final id = mappingId.trim().toLowerCase();
    final root = _readRoot();
    final services = Map<String, dynamic>.from(_servicesPayload(root));
    final likes = _readStringList(services['like']);
    if (!likes.contains(id)) likes.add(id);
    services['like'] = likes;
    root['services'] = services;
    _writeRoot(root);
  }

  void rememberViewedService(String mappingId) {
    final id = mappingId.trim().toLowerCase();
    final root = _readRoot();
    final services = Map<String, dynamic>.from(_servicesPayload(root));
    final kept = readServiceViewEntries().where((e) => e.id != id).toList();
    kept.add(InteractViewEntry(id: id, recordedAt: DateTime.now().toUtc().toIso8601String()));
    services['view'] = kept
        .map((e) => {'mappingId': e.id, 'recordedAt': e.recordedAt})
        .toList();
    root['services'] = services;
    _writeRoot(root);
  }

  bool hasLocalEntries() {
    return readBranchViewEntries().isNotEmpty ||
        readServiceViewEntries().isNotEmpty ||
        readBranchLikeIds().isNotEmpty ||
        readServiceLikeMappingIds().isNotEmpty;
  }

  List<InteractViewEntry> _pruneViewEntries(List<InteractViewEntry> entries) {
    final cutoff = DateTime.now().toUtc().millisecondsSinceEpoch - kInteractViewTtlMs;
    return entries.where((e) {
      final t = DateTime.tryParse(e.recordedAt)?.toUtc().millisecondsSinceEpoch;
      return t != null && t >= cutoff;
    }).toList();
  }
}
