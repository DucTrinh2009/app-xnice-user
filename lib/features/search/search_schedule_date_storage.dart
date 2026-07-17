import 'package:shared_preferences/shared_preferences.dart';

const _storageKey = 'onice-search-schedule-date';

/// Parity Web `search-schedule-date-storage` — persists hero/search date filter.
class SearchScheduleDateStorage {
  SearchScheduleDateStorage(this._prefs);

  final SharedPreferences _prefs;

  static Future<SearchScheduleDateStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SearchScheduleDateStorage(prefs);
  }

  DateTime? read() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> write(DateTime date) async {
    await _prefs.setString(_storageKey, date.toUtc().toIso8601String());
  }

  Future<void> clear() async {
    await _prefs.remove(_storageKey);
  }
}
