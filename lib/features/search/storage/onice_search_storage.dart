import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/discovery_constants.dart';
import '../../../core/storage/storage_keys.dart';

const oniceSearchProvinceField = 'province';
const oniceSearchKeywordField = 'keyword';
const oniceSearchRecentQueriesField = 'recentQueries';
const oniceSearchScheduleDateField = 'scheduleDate';

class StoredSearchProvince {
  const StoredSearchProvince({
    required this.id,
    required this.countryId,
    required this.code,
    required this.name,
    required this.slug,
    required this.adminUnitType,
    this.regionLabel,
    required this.selectedAt,
  });

  factory StoredSearchProvince.fromJson(Map<String, dynamic> json) =>
      StoredSearchProvince(
        id: json['id'] as String,
        countryId: json['countryId'] as String,
        code: json['code'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String,
        adminUnitType: json['adminUnitType'] as String,
        regionLabel: json['regionLabel'] as String?,
        selectedAt: json['selectedAt'] as String,
      );

  final String id;
  final String countryId;
  final String code;
  final String name;
  final String slug;
  final String adminUnitType;
  final String? regionLabel;
  final String selectedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryId': countryId,
        'code': code,
        'name': name,
        'slug': slug,
        'adminUnitType': adminUnitType,
        'regionLabel': regionLabel,
        'selectedAt': selectedAt,
      };
}

class SearchRecentQuery {
  const SearchRecentQuery({
    required this.text,
    required this.searchedAt,
    this.tab = 'all',
  });

  factory SearchRecentQuery.fromJson(Map<String, dynamic> json) =>
      SearchRecentQuery(
        text: json['text'] as String,
        searchedAt: json['searchedAt'] as String,
        tab: json['tab'] as String? ?? 'all',
      );

  final String text;
  final String searchedAt;
  final String tab;

  Map<String, dynamic> toJson() => {
        'text': text,
        'searchedAt': searchedAt,
        'tab': tab,
      };
}


class StoredSearchScheduleDate {
  const StoredSearchScheduleDate({
    required this.date,
    required this.selectedAt,
  });

  factory StoredSearchScheduleDate.fromJson(Map<String, dynamic> json) =>
      StoredSearchScheduleDate(
        date: json['date'] as String,
        selectedAt: json['selectedAt'] as String,
      );

  final String date;
  final String selectedAt;

  Map<String, dynamic> toJson() => {'date': date, 'selectedAt': selectedAt};
}

String formatScheduleDateKey(DateTime date) {
  final y = date.year;
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${y}-${m}-${d}';
}

bool isScheduleDateBeforeToday(DateTime date) {
  final today = DateTime.now();
  final key = formatScheduleDateKey(date);
  final todayKey = formatScheduleDateKey(
    DateTime(today.year, today.month, today.day),
  );
  return key.compareTo(todayKey) < 0;
}

DateTime storedScheduleDateToDate(StoredSearchScheduleDate stored) {
  final parts = stored.date.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}


class OniceSearchStorage {
  OniceSearchStorage(this._prefs);

  final SharedPreferences _prefs;

  Map<String, dynamic> _readAll() {
    final raw = _prefs.getString(kStorageKeyONiceSearch);
    if (raw == null || raw.isEmpty) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> _merge(Map<String, dynamic> patch) async {
    final next = {..._readAll(), ...patch};
    await _prefs.setString(kStorageKeyONiceSearch, jsonEncode(next));
  }

  StoredSearchProvince? getProvince() {
    final raw = _readAll()[oniceSearchProvinceField];
    if (raw is! Map) return null;
    try {
      return StoredSearchProvince.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> setProvince(StoredSearchProvince province) =>
      _merge({oniceSearchProvinceField: province.toJson()});

  Future<void> clearProvince() async {
    final base = _readAll();
    base.remove(oniceSearchProvinceField);
    await _prefs.setString(kStorageKeyONiceSearch, jsonEncode(base));
  }

  String? getKeyword() {
    final raw = _readAll()[oniceSearchKeywordField];
    return raw is String ? raw : null;
  }

  Future<void> setKeyword(String keyword) =>
      _merge({oniceSearchKeywordField: keyword.trim()});

  List<SearchRecentQuery> getRecentQueries() {
    final raw = _readAll()[oniceSearchRecentQueriesField];
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => SearchRecentQuery.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }


  StoredSearchScheduleDate? getScheduleDate() {
    final raw = _readAll()[oniceSearchScheduleDateField];
    if (raw is! Map) return null;
    try {
      final stored = StoredSearchScheduleDate.fromJson(Map<String, dynamic>.from(raw));
      final date = storedScheduleDateToDate(stored);
      if (isScheduleDateBeforeToday(date)) {
        clearScheduleDate();
        return null;
      }
      return stored;
    } catch (_) {
      return null;
    }
  }

  DateTime? readScheduleDate() {
    final stored = getScheduleDate();
    return stored == null ? null : storedScheduleDateToDate(stored);
  }

  Future<void> setScheduleDate(DateTime date) async {
    if (isScheduleDateBeforeToday(date)) {
      await clearScheduleDate();
      return;
    }
    await _merge({
      oniceSearchScheduleDateField: StoredSearchScheduleDate(
        date: formatScheduleDateKey(date),
        selectedAt: DateTime.now().toUtc().toIso8601String(),
      ).toJson(),
    });
  }

  Future<void> clearScheduleDate() async {
    final base = _readAll();
    base.remove(oniceSearchScheduleDateField);
    await _prefs.setString(kStorageKeyONiceSearch, jsonEncode(base));
  }

  Future<void> addRecentQuery(String text, {String tab = 'all'}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final existing = getRecentQueries()
        .where((q) => q.text.toLowerCase() != trimmed.toLowerCase())
        .toList();
    final next = [
      SearchRecentQuery(
        text: trimmed,
        searchedAt: DateTime.now().toIso8601String(),
        tab: tab,
      ),
      ...existing,
    ].take(kSearchRecentQueriesMax).toList();
    await _merge({
      oniceSearchRecentQueriesField: next.map((e) => e.toJson()).toList(),
    });
  }
}

Future<OniceSearchStorage> createOniceSearchStorage() async {
  final prefs = await SharedPreferences.getInstance();
  return OniceSearchStorage(prefs);
}
