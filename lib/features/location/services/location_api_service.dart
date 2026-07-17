import 'package:dio/dio.dart';

import '../../../core/constants/discovery_constants.dart';
import '../../../core/http/api_envelope.dart';
import '../../../core/http/api_request.dart';
import '../../../core/http/json_parse.dart';
import '../../discovery/constants/discovery_api_paths.dart';
import '../models/province_models.dart';

class LocationApiService {
  LocationApiService(this._dio);

  final Dio _dio;

  Future<List<ProvinceListItem>> listProvinces({
    String countryId = kDefaultCountryId,
    String? keyword,
  }) async {
    try {
      final envelope = await getEnvelope<List<dynamic>>(
        _dio,
        DiscoveryApiPaths.provinces,
        queryParameters: {
          'countryId': countryId,
          if (keyword != null && keyword.trim().isNotEmpty)
            'keyword': keyword.trim(),
        },
        resultParser: (json) => jsonList(json),
      );
      final raw = unwrapResultObj(envelope);
      return jsonMapList(raw).map(ProvinceListItem.fromJson).toList();
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}
