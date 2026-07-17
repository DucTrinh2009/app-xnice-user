import 'package:dio/dio.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/http/api_request.dart';
import '../../../core/http/json_parse.dart';
import '../../discovery/constants/discovery_api_paths.dart';
import '../models/search_models.dart';

class SearchApiService {
  SearchApiService(this._dio);

  final Dio _dio;

  Future<SearchSuggestionsResult> getSuggestions(String q) async {
    try {
      final trimmed = q.trim();
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.searchSuggestions,
        queryParameters: trimmed.isEmpty ? null : {'q': trimmed},
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return SearchSuggestionsResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<SearchQueryResult> query({
    required String q,
    String tab = 'all',
    String? provinceId,
    String? countryId,
    int page = 1,
    int? pageSize,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'q': q,
        'tab': tab,
        'page': page,
        if (provinceId != null) 'provinceId': provinceId,
        if (countryId != null) 'countryId': countryId,
        if (pageSize != null && pageSize > 0) 'pageSize': pageSize,
      };
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.searchQuery,
        queryParameters: queryParameters,
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return SearchQueryResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}
