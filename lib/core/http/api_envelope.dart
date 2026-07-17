import 'json_parse.dart';

class ApiEnvelopeError {
  const ApiEnvelopeError({
    required this.field,
    required this.message,
    required this.code,
  });

  factory ApiEnvelopeError.fromJson(Map<String, dynamic> json) {
    return ApiEnvelopeError(
      field: jsonStringRequired(json['field']),
      message: jsonStringRequired(json['message']),
      code: jsonStringRequired(json['code']),
    );
  }

  final String field;
  final String message;
  final String code;
}

class ApiEnvelopeLocation {
  const ApiEnvelopeLocation({
    required this.lang,
    required this.timeZone,
    this.timeNowUtc,
  });

  factory ApiEnvelopeLocation.fromJson(Map<String, dynamic> json) {
    return ApiEnvelopeLocation(
      lang: jsonStringRequired(json['lang']),
      timeZone: jsonStringRequired(json['timeZone']),
      timeNowUtc: jsonString(json['timeNowUTC']),
    );
  }

  final String lang;
  final String timeZone;
  final String? timeNowUtc;
}

class ApiEnvelopeMeta {
  const ApiEnvelopeMeta({
    required this.pageIndex,
    required this.pageSize,
    required this.totalRecords,
    required this.pageCount,
  });

  factory ApiEnvelopeMeta.fromJson(Map<String, dynamic> json) {
    return ApiEnvelopeMeta(
      pageIndex: jsonInt(json['pageIndex']),
      pageSize: jsonInt(json['pageSize']),
      totalRecords: jsonInt(json['totalRecords']),
      pageCount: jsonInt(json['pageCount']),
    );
  }

  final int pageIndex;
  final int pageSize;
  final int totalRecords;
  final int pageCount;
}

class ApiEnvelope<T> {
  const ApiEnvelope({
    required this.isSucceeded,
    required this.statusCode,
    required this.resultObj,
    required this.meta,
    required this.errorCode,
    required this.errors,
    required this.requestId,
    required this.location,
    this.message,
  });

  factory ApiEnvelope.fromJson(
    Map<String, dynamic> json, {
    T Function(Object? json)? resultParser,
  }) {
    final rawResult = json['resultObj'];
    final locationMap = jsonMap(json['location']);
    return ApiEnvelope<T>(
      isSucceeded: jsonBool(json['isSucceeded']),
      statusCode: jsonInt(json['statusCode']),
      resultObj: resultParser != null ? resultParser(rawResult) : rawResult as T?,
      meta: jsonMap(json['meta']) != null
          ? ApiEnvelopeMeta.fromJson(jsonMap(json['meta'])!)
          : null,
      errorCode: jsonString(json['errorCode']),
      errors: json['errors'] is List
          ? jsonMapList(json['errors'])
              .map(ApiEnvelopeError.fromJson)
              .toList()
          : null,
      requestId: jsonStringRequired(json['requestId']),
      location: locationMap != null
          ? ApiEnvelopeLocation.fromJson(locationMap)
          : null,
      message: jsonString(json['message']),
    );
  }

  final bool isSucceeded;
  final int statusCode;
  final T? resultObj;
  final ApiEnvelopeMeta? meta;
  final String? errorCode;
  final List<ApiEnvelopeError>? errors;
  final String requestId;
  final ApiEnvelopeLocation? location;
  final String? message;
}

class ApiException implements Exception {
  ApiException({
    required this.errorCode,
    required this.errors,
    required this.statusCode,
    this.message,
  });

  final String? errorCode;
  final List<ApiEnvelopeError>? errors;
  final int statusCode;
  final String? message;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, errorCode: $errorCode, message: $message)';
}

T unwrapResultObj<T>(ApiEnvelope<T> envelope) {
  if (!envelope.isSucceeded) {
    throw ApiException(
      errorCode: envelope.errorCode,
      errors: envelope.errors,
      statusCode: envelope.statusCode,
      message: envelope.message,
    );
  }
  return envelope.resultObj as T;
}
