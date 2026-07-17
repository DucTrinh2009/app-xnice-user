import '../constants/api_constants.dart';

String? resolveMediaUrl(String? path) {
  if (path == null) return null;
  final trimmed = path.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  final normalized = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return '$kApiImageBaseUrl$normalized';
}
