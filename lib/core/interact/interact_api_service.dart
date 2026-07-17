import 'dart:convert';

import 'package:dio/dio.dart';

import '../http/api_envelope.dart';
import '../http/api_request.dart';
import '../http/json_parse.dart';
import 'interact_constants.dart';
import 'interact_models.dart';

class InteractApiService {
  InteractApiService(this._dio);

  final Dio _dio;

  Future<InteractListResult> fetchListForUser({
    required List<InteractListRequestItem> items,
    required String lang,
  }) async {
    if (items.isEmpty) return const InteractListResult(items: []);
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        InteractApiPaths.listForUser,
        queryParameters: {
          'items': jsonEncode(items.map((e) => e.toJson()).toList()),
          'lang': lang,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return InteractListResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<InteractListResult> fetchCustomerInteractList({
    required String bearerToken,
    required List<InteractListRequestItem> items,
    required String lang,
  }) async {
    if (items.isEmpty) return const InteractListResult(items: []);
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        InteractApiPaths.customerInteractList,
        queryParameters: {
          'items': jsonEncode(items.map((e) => e.toJson()).toList()),
          'lang': lang,
        },
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return InteractListResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  /// Best-effort — caller swallows errors.
  Future<void> saveServiceInteract({
    required String mappingId,
    bool view = false,
    bool like = false,
    bool share = false,
  }) async {
    if (!view && !like && !share) return;
    try {
      await postEnvelope<Map<String, dynamic>>(
        _dio,
        InteractApiPaths.serviceInteract(mappingId),
        data: {
          if (view) 'totalViewCount': 1,
          if (like) 'totalLikeCount': 1,
          if (share) 'totalShareCount': 1,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
    } on DioException {
      // Swallow — analytics must not block UX.
    } catch (_) {}
  }

  /// Best-effort — caller swallows errors.
  Future<void> saveBranchInteract({
    required String branchId,
    bool view = false,
    bool like = false,
    bool share = false,
  }) async {
    if (!view && !like && !share) return;
    try {
      await postEnvelope<Map<String, dynamic>>(
        _dio,
        InteractApiPaths.branchInteract(branchId),
        data: {
          if (view) 'totalViewCount': 1,
          if (like) 'totalLikeCount': 1,
          if (share) 'totalShareCount': 1,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
    } on DioException {
      // Swallow — analytics must not block UX.
    } catch (_) {}
  }
}
