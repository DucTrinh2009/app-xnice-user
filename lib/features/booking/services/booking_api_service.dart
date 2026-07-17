import 'package:dio/dio.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/http/api_request.dart';
import '../../../core/http/json_parse.dart';
import '../constants/booking_api_paths.dart';
import '../models/onice_book_models.dart';

class BookingApiService {
  BookingApiService(this._dio);

  final Dio _dio;

  Future<AnonymousTokenResult> createAnonymousToken({String? deviceId}) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.anonymousToken,
        data: {
          'platform': 'flutter',
          if (deviceId != null) 'deviceId': deviceId,
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return AnonymousTokenResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<BookingWebResult> submitWebBooking({
    required String bearerToken,
    required String branchId,
    required String scheduledDate,
    required String startTimeLocal,
    required List<String> serviceIds,
    String? staffId,
    OniceBookCustomer? customer,
    String? note,
  }) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.bookingWeb,
        data: {
          'branchId': branchId,
          'scheduledDate': scheduledDate,
          'startTimeLocal': startTimeLocal,
          'serviceIds': serviceIds,
          if (staffId != null && staffId.isNotEmpty) 'staffId': staffId,
          if (customer != null)
            'customer': {
              if (customer.customerId != null) 'customerId': customer.customerId,
              if (customer.lastName != null) 'lastName': customer.lastName,
              if (customer.firstName != null) 'firstName': customer.firstName,
              if (customer.phone != null) 'phone': customer.phone,
              'phoneCode': customer.phoneCode,
              if (customer.email != null) 'email': customer.email,
            },
          if (note != null && note.isNotEmpty) 'note': note,
        },
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return BookingWebResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<BookingInfoForUser> getBookingInfoForUser({
    required String code,
    required String contact,
  }) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.bookingInfoForUser,
        queryParameters: {'code': code, 'contact': contact},
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      return BookingInfoForUser.fromJson(
        requireJsonMap(result['booking'], field: 'booking'),
      );
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<void> cancelBooking({
    required String bearerToken,
    required String bookingId,
  }) async {
    try {
      final envelope = await _dio.delete<Map<String, dynamic>>(
        BookingApiPaths.removeBookingByUser(bookingId),
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
      );
      final parsed = ApiEnvelope<dynamic>.fromJson(envelope.data ?? {});
      if (!parsed.isSucceeded) {
        throw ApiException(
          errorCode: parsed.errorCode,
          errors: parsed.errors,
          statusCode: parsed.statusCode,
        );
      }
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}
