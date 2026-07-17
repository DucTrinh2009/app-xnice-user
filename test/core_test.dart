import 'package:dio/dio.dart';
import 'package:onice_user_app/core/http/api_client.dart';
import 'package:test/test.dart';

void main() {
  group('ApiClient headers', () {
    test('injects required and optional headers', () async {
      final client = ApiClient(
        lang: 'vi',
        deviceIdProvider: () async => 'test-device-id',
      );

      Map<String, dynamic>? capturedHeaders;
      client.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedHeaders = Map<String, dynamic>.from(options.headers);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {},
              ),
            );
          },
        ),
      );

      await client.dio.get('/health');

      expect(capturedHeaders!['Accept-Language'], 'vi-VN');
      expect(capturedHeaders!['x-request-id'], isNotEmpty);
      expect(capturedHeaders!['x-device-type'], 'mobile');
      expect(capturedHeaders!['x-device-id'], 'test-device-id');
      expect(capturedHeaders!['x-platform'], 'flutter');
      expect(capturedHeaders!['x-time-zone'], 'Asia/Ho_Chi_Minh');
    });

    test('maps en lang to en-US Accept-Language', () async {
      final client = ApiClient(
        lang: 'en',
        deviceIdProvider: () async => 'id',
      );

      Map<String, dynamic>? capturedHeaders;
      client.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedHeaders = Map<String, dynamic>.from(options.headers);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {},
              ),
            );
          },
        ),
      );

      await client.dio.get('/health');
      expect(capturedHeaders!['Accept-Language'], 'en-US');
    });
  });
}
