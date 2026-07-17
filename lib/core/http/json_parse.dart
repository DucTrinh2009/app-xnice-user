/// Safe JSON field parsing aligned with OnNice API shapes.
String? jsonString(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  return value.toString();
}

String jsonStringRequired(dynamic value, {String fallback = ''}) {
  return jsonString(value) ?? fallback;
}

int jsonInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value.trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

double? jsonDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

bool jsonBool(dynamic value, {bool fallback = false}) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.toLowerCase();
    if (lower == 'true' || lower == 't' || lower == '1') return true;
    if (lower == 'false' || lower == 'f' || lower == '0') return false;
  }
  return fallback;
}

Map<String, dynamic>? jsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

Map<String, dynamic> requireJsonMap(dynamic value, {String field = 'object'}) {
  final map = jsonMap(value);
  if (map == null) {
    throw FormatException('Expected map for $field, got ${value.runtimeType}');
  }
  return map;
}

List<dynamic> jsonList(dynamic value) {
  if (value is List) return value;
  return const [];
}

List<Map<String, dynamic>> jsonMapList(dynamic value) {
  return jsonList(value).whereType<Map>().map(Map<String, dynamic>.from).toList();
}

List<String> jsonStringList(dynamic value) {
  return jsonList(value).map(jsonString).whereType<String>().toList();
}

List<T> jsonObjectList<T>(
  dynamic value,
  T Function(Map<String, dynamic> json) fromJson,
) {
  return jsonMapList(value).map(fromJson).toList();
}

T? jsonObject<T>(
  dynamic value,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final map = jsonMap(value);
  if (map == null) return null;
  return fromJson(map);
}
