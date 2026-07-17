import 'package:dio/dio.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/http/api_request.dart';
import '../../../core/http/json_parse.dart';
import '../../discovery/constants/discovery_api_paths.dart';
import '../config/home_content_blocks_fallback.dart';
import '../models/home_content_block_models.dart';
import '../models/home_section_models.dart';

class HomeApiService {
  HomeApiService(this._dio);

  final Dio _dio;


  Future<HomeContentBlocksResult> getContentBlocks() async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.homeContentBlocks,
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      final parsed = HomeContentBlocksResult.fromJson(result);
      if (parsed.blocks.isEmpty) {
        return HomeContentBlocksResult(
          blocks: homeContentBlocksFallback,
          version: 'fallback',
          source: 'static_config',
        );
      }
      return parsed;
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<List<HomeBrandItem>> getBrandCarouselItems({int limit = 10}) =>
      _fetchItems('brand_carousel', limit, HomeBrandItem.fromJson);

  Future<List<HomeServiceItem>> getServiceExperienceItems({int limit = 6}) =>
      _fetchItems('service_experience', limit, HomeServiceItem.fromJson);

  Future<List<HomeStaffItem>> getStaffCarouselItems({int limit = 10}) =>
      _fetchItems('staff_carousel', limit, HomeStaffItem.fromJson);

  Future<List<HomePostItem>> getBlogHomePosts({int limit = 8}) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.blogHome,
        queryParameters: {'limit': limit},
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      return jsonObjectList(result['items'], HomePostItem.fromJson);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<List<T>> _fetchItems<T>(
    String sectionKey,
    int limit,
    T Function(Map<String, dynamic>) parser,
  ) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.homeSectionItems(sectionKey),
        queryParameters: {'limit': limit},
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      return jsonObjectList(result['items'], parser);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}
