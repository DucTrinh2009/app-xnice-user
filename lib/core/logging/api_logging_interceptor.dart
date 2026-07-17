import 'package:dio/dio.dart';

import 'app_logger.dart';

/// Logs HTTP requests/responses/errors to [AppLogger].
class ApiLoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.instance.log(
      'API',
      '→ ${options.method} ${options.uri}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final data = response.data;
    final preview = data is Map || data is List
        ? AppLogger.instance.truncate(data.toString())
        : AppLogger.instance.truncate(data?.toString());
    AppLogger.instance.log(
      'API',
      '← ${response.statusCode} ${response.requestOptions.uri} $preview',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    final body = AppLogger.instance.truncate(err.response?.data?.toString());
    AppLogger.instance.log(
      'API',
      '✗ ${err.requestOptions.method} ${err.requestOptions.uri}'
      ' status=$status type=${err.type} message=${err.message} body=$body',
    );
    handler.next(err);
  }
}
