import 'package:dio/dio.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/http/api_request.dart';
import '../../../core/http/json_parse.dart';
import '../../discovery/constants/discovery_api_paths.dart';
import '../models/service_group_models.dart';
import '../models/service_info_models.dart';
import '../models/service_list_models.dart';

class ServiceApiService {
  ServiceApiService(this._dio);

  final Dio _dio;

  Future<ServiceListResult> listServices({
    String? provinceId,
    String? serviceGroupSlug,
    int? minPrice,
    int? maxPrice,
    int page = 1,
    int pageSize = 12,
    String sortBy = 'views',
  }) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.serviceList,
        queryParameters: {
          if (provinceId != null) 'provinceId': provinceId,
          if (serviceGroupSlug != null) 'serviceGroupSlug': serviceGroupSlug,
          if (minPrice != null) 'minPrice': minPrice,
          if (maxPrice != null) 'maxPrice': maxPrice,
          'page': page,
          'pageSize': pageSize,
          'sortBy': sortBy,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      final items = jsonObjectList(result['items'], ServiceListItem.fromJson);
      final meta = envelope.meta;
      return ServiceListResult(
        items: items,
        totalRecords: meta?.totalRecords ?? items.length,
        pageIndex: meta?.pageIndex ?? page,
        pageCount: meta?.pageCount ?? 1,
      );
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<List<ServiceGroupListItem>> listServiceGroups({
    bool visibleOnUserMenu = true,
  }) async {
    try {
      final envelope = await getEnvelope<List<dynamic>>(
        _dio,
        DiscoveryApiPaths.serviceGroupList,
        queryParameters: {if (visibleOnUserMenu) 'isVisibleOnUserMenu': 'true'},
        resultParser: (json) {
          if (json is List) return json;
          return <dynamic>[];
        },
      );
      final raw = unwrapResultObj(envelope);
      return raw
          .whereType<Map>()
          .map(
            (e) => ServiceGroupListItem.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<ServiceInfoDetail> getServiceInfo(ServiceInfoLookup lookup) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.serviceInfo,
        queryParameters: {
          if (lookup.mappingId != null) 'mappingId': lookup.mappingId,
          if (lookup.serviceSlug != null) 'serviceSlug': lookup.serviceSlug,
          if (lookup.serviceCode != null) 'serviceCode': lookup.serviceCode,
          if (lookup.branchId != null) 'branchId': lookup.branchId,
          if (lookup.serviceId != null) 'serviceId': lookup.serviceId,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return ServiceInfoDetail.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<ServicePageContext> getServicePageContext({
    String? mappingId,
    String? branchId,
    String? serviceId,
  }) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.servicePageContext,
        queryParameters: {
          if (mappingId != null) 'mappingId': mappingId,
          if (branchId != null) 'branchId': branchId,
          if (serviceId != null) 'serviceId': serviceId,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return ServicePageContext.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}
