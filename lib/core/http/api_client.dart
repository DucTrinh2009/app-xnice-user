import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../constants/api_constants.dart';
import '../logging/api_logging_interceptor.dart';

const _uuid = Uuid();

String acceptLanguageFromLang(String lang) {
  switch (lang) {
    case 'en':
      return 'en-US';
    case 'vi':
    default:
      return 'vi-VN';
  }
}

class ApiClient {
  ApiClient({
    required String lang,
    required Future<String> Function() deviceIdProvider,
    Dio? dio,
    String? baseUrl,
  }) : _lang = lang,
       _deviceIdProvider = deviceIdProvider,
       dio = dio ?? Dio() {
    this.dio.options = BaseOptions(
      baseUrl: baseUrl ?? kApiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    this.dio.interceptors.add(ApiLoggingInterceptor());
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.headers['Accept-Language'] = acceptLanguageFromLang(_lang);
          options.headers['x-request-id'] = _uuid.v4();
          // MVP fallback for Vietnam market. Replace with device IANA timezone when supported.
          options.headers['x-time-zone'] = 'Asia/Ho_Chi_Minh';
          options.headers['x-device-type'] = 'mobile';
          options.headers['x-device-id'] = await _deviceIdProvider();
          options.headers['x-platform'] = 'flutter';
          handler.next(options);
        },
      ),
    );
  }

  final Dio dio;
  String _lang;
  final Future<String> Function() _deviceIdProvider;

  void updateLang(String lang) => _lang = lang;
}
