import 'package:dio/dio.dart';

import '../../../core/constants/discovery_constants.dart';
import '../../../core/http/api_envelope.dart';
import '../../../core/http/api_request.dart';
import '../../../core/http/json_parse.dart';
import '../../../core/storage/customer_session_storage.dart';
import '../../auth/constants/auth_api_paths.dart';
import '../../auth/models/auth_models.dart';
import '../../booking/constants/booking_api_paths.dart';
import '../../booking/models/onice_book_models.dart';

class CustomerApiService {
  CustomerApiService({
    required Dio dio,
    required CustomerSessionStorage sessionStorage,
  })  : _dio = dio,
        _sessionStorage = sessionStorage;

  final Dio _dio;
  final CustomerSessionStorage _sessionStorage;

  Future<String?> _token() async {
    final session = await _sessionStorage.loadSession();
    return session?.accessToken;
  }

  Future<String?> getAccessToken() => _token();

  Future<CustomerProfile> getProfile() async {
    final token = await _token();
    if (token == null) {
      throw ApiException(statusCode: 401, errorCode: 'UNAUTHORIZED', errors: null);
    }
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.customerProfile,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return CustomerProfile.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<CustomerProfile> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
  }) async {
    final token = await _token();
    if (token == null) {
      throw ApiException(statusCode: 401, errorCode: 'UNAUTHORIZED', errors: null);
    }
    try {
      final envelope = await patchEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.customerProfile,
        data: {
          if (firstName != null) 'firstName': firstName,
          if (lastName != null) 'lastName': lastName,
          if (phone != null) 'phone': phone,
          if (email != null) 'email': email,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return CustomerProfile.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }


  Future<void> updatePassword({
    String? currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final token = await _token();
    if (token == null) {
      throw ApiException(statusCode: 401, errorCode: 'UNAUTHORIZED', errors: null);
    }
    try {
      final envelope = await patchEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.customerProfilePassword,
        data: {
          if (currentPassword != null && currentPassword.isNotEmpty)
            'currentPassword': currentPassword,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      unwrapResultObj(envelope);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<List<CustomerBookingListItem>> listBookings({
    required String customerId,
    required String scope,
    int page = 1,
  }) async {
    final token = await _token();
    if (token == null) {
      throw ApiException(statusCode: 401, errorCode: 'UNAUTHORIZED', errors: null);
    }
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.customerBookingList,
        queryParameters: {
          'customerId': customerId,
          'scope': scope,
          if (scope == 'history') 'page': page,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      return jsonObjectList(result['items'], CustomerBookingListItem.fromJson);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<bool> accountCheckExists(String email) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.accountCheck,
        data: {'email': email.trim()},
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      return jsonBool(result['existsAny']);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<BookingInfoForUser> getCustomerBookingInfo({
    required String bookingId,
  }) async {
    final token = await _token();
    if (token == null) {
      throw ApiException(statusCode: 401, errorCode: 'UNAUTHORIZED', errors: null);
    }
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.customerBookingInfo,
        queryParameters: {'bookingId': bookingId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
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

  Future<CustomerLookupByEmailResult> lookupByEmail(
    String email, {
    required String bearerToken,
  }) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.lookupByEmail,
        queryParameters: {'email': email.trim()},
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return CustomerLookupByEmailResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<void> registerProvider({
    required String bearerToken,
    required String email,
    required String password,
    required String displayName,
    required String partnerType,
    required String otpId,
    required String otpCode,
    String? phoneNumber,
  }) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        BookingApiPaths.providerInsert,
        data: {
          'displayName': displayName.trim(),
          'countryId': kDefaultCountryId,
          'email': email.trim(),
          'partnerType': partnerType,
          'password': password,
          if (phoneNumber != null && phoneNumber.isNotEmpty)
            'phoneNumber': phoneNumber,
          'otp': {
            'otpId': otpId,
            'purpose': 'account_register',
            'channel': 'email',
            'code': otpCode,
          },
        },
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      unwrapResultObj(envelope);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<OtpSendResult> sendProviderOtp({
    required String bearerToken,
    required String email,
  }) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.otpSend,
        data: {
          'purpose': 'account_register',
          'channel': 'email',
          'destination': email.trim(),
          'metadata': {'accountType': 'provider'},
        },
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return OtpSendResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}
