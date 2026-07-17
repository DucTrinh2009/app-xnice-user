import '../../features/search/models/search_models.dart';

/// Parity onice-web `resolve-search-suggestion-href.ts`.
String? resolveSearchSuggestionRoute(SearchSuggestionItem item) {
  final keyword = item.keyword.trim();
  if (keyword.isEmpty) return '/search';

  if (item.resolutionType == 'free_text') {
    return null;
  }

  final path = item.targetEntityPath?.trim();
  if (path != null && path.isNotEmpty) {
    if (item.targetEntityType == 'branch' || item.targetEntityType == 'staff') {
      return '/shop/$path';
    }
    if (item.targetEntityType == 'service') {
      return '/product/$path';
    }
  }

  return null;
}
