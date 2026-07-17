import 'package:dio/dio.dart';

import 'api_envelope.dart';

Future<ApiEnvelope<T>> postEnvelope<T>(
  Dio dio,
  String path, {
  Object? data,
  Map<String, dynamic>? queryParameters,
  Options? options,
  T Function(Object? json)? resultParser,
}) async {
  final response = await dio.post<Map<String, dynamic>>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
  );
  return ApiEnvelope.fromJson(response.data ?? {}, resultParser: resultParser);
}

Future<ApiEnvelope<T>> getEnvelope<T>(
  Dio dio,
  String path, {
  Map<String, dynamic>? queryParameters,
  Options? options,
  T Function(Object? json)? resultParser,
}) async {
  final response = await dio.get<Map<String, dynamic>>(
    path,
    queryParameters: queryParameters,
    options: options,
  );
  return ApiEnvelope.fromJson(response.data ?? {}, resultParser: resultParser);
}

Future<ApiEnvelope<T>> patchEnvelope<T>(
  Dio dio,
  String path, {
  Object? data,
  Options? options,
  T Function(Object? json)? resultParser,
}) async {
  final response = await dio.patch<Map<String, dynamic>>(
    path,
    data: data,
    options: options,
  );
  return ApiEnvelope.fromJson(response.data ?? {}, resultParser: resultParser);
}

ApiException toApiException(DioException error) {
  final data = error.response?.data;
  if (data is Map<String, dynamic>) {
    final envelope = ApiEnvelope<dynamic>.fromJson(data);
    return ApiException(
      errorCode: envelope.errorCode,
      errors: envelope.errors,
      statusCode: envelope.statusCode,
    );
  }
  return ApiException(
    errorCode: null,
    errors: null,
    statusCode: error.response?.statusCode ?? 0,
  );
}
