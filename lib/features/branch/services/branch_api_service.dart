import 'package:dio/dio.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/http/api_request.dart';
import '../../../core/http/json_parse.dart';
import '../../discovery/constants/discovery_api_paths.dart';
import '../models/branch_detail_models.dart';
import '../models/branch_list_models.dart';
import '../models/branch_service_list_models.dart';
import '../models/branch_staff_models.dart';

class BranchApiService {
  BranchApiService(this._dio);

  final Dio _dio;

  Future<BranchListResult> listBranches({
    String? keyword,
    String? provinceId,
    String? countryId,
    String? partnerType,
    int page = 1,
    int pageSize = 6,
    String sortBy = 'views',
  }) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.branchList,
        queryParameters: {
          if (keyword != null && keyword.isNotEmpty) 'keyword': keyword,
          if (provinceId != null) 'provinceId': provinceId,
          if (countryId != null) 'countryId': countryId,
          if (partnerType != null) 'partnerType': partnerType,
          'page': page,
          'pageSize': pageSize,
          'sortBy': sortBy,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      final items = jsonObjectList(result['items'], BranchListItem.fromJson);
      final meta = envelope.meta;
      return BranchListResult(
        items: items,
        totalRecords: meta?.totalRecords ?? items.length,
        pageIndex: meta?.pageIndex ?? page,
        pageCount: meta?.pageCount ?? 1,
      );
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<BranchDetail> getBranchInfo(BranchInfoLookup lookup) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.branchInfo,
        queryParameters: {
          if (lookup.id != null) 'id': lookup.id,
          if (lookup.slug != null) 'slug': lookup.slug,
          if (lookup.code != null) 'code': lookup.code,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      return BranchDetail.fromJson(
        requireJsonMap(result['branch'], field: 'branch'),
      );
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<BranchServiceListResult> getBranchServices(String branchId) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.branchServices(branchId),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      final items = jsonObjectList(result['items'], BranchServiceItem.fromJson);
      final branch = jsonMap(result['branch']);
      return BranchServiceListResult(
        branchId: jsonString(branch?['id']) ?? branchId,
        items: items,
      );
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<List<BranchStaffItem>> getBranchStaff(String branchId) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        DiscoveryApiPaths.branchStaff(branchId),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      return jsonObjectList(result['items'], BranchStaffItem.fromJson);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}
