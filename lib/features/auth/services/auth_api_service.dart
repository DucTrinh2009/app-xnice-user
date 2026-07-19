import 'package:dio/dio.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/http/api_request.dart';
import '../../../core/http/json_parse.dart';
import '../../../core/storage/customer_session_storage.dart';
import '../constants/auth_api_paths.dart';
import '../models/auth_models.dart';

class AuthApiService {
  AuthApiService({
    required Dio dio,
    required CustomerSessionStorage sessionStorage,
  })  : _dio = dio,
        _sessionStorage = sessionStorage;

  final Dio _dio;
  final CustomerSessionStorage _sessionStorage;

  Future<AnonymousTokenResult> getAnonymousToken() async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.anonymousToken,
        data: {'accountType': 'customer'},
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return AnonymousTokenResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<AccountCheckResult> checkAccount(String email) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.accountCheck,
        data: AccountCheckRequest(email: email).toJson(),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return AccountCheckResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<OtpSendResult> sendOtp({
    required String email,
    required String purpose,
  }) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.otpSend,
        data: OtpSendRequest(email: email, purpose: purpose).toJson(),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      final result = unwrapResultObj(envelope);
      return OtpSendResult.fromJson(result);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<CustomerAuthLoginResult> loginWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.loginPassword,
        data: {'email': email, 'password': password},
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return CustomerAuthLoginResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<CustomerAuthLoginResult> loginWithOtp({
    required String email,
    required String otpId,
    required String code,
  }) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.loginOtp,
        data: {
          'email': email,
          'otp': {'otpId': otpId, 'code': code},
        },
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return CustomerAuthLoginResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<CustomerLookupByEmailResult> lookupByEmail(String email) async {
    try {
      final envelope = await getEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.lookupByEmail,
        queryParameters: {'email': email},
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return CustomerLookupByEmailResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<CustomerRegisterResult> register({
    required String email,
    required String otpId,
    required String code,
  }) async {
    try {
      final envelope = await postEnvelope<Map<String, dynamic>>(
        _dio,
        AuthApiPaths.register,
        data: CustomerRegisterRequest(
          email: email,
          otp: OtpPayload(otpId: otpId, code: code),
        ).toJson(),
        resultParser: (json) => requireJsonMap(json, field: 'resultObj'),
      );
      return CustomerAuthLoginResult.fromJson(unwrapResultObj(envelope));
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<void> quickSetupProfile(
    CustomerProfileQuickSetupRequest request,
  ) async {
    final token = await _sessionStorage.getToken();
    try {
      final envelope = await patchEnvelope<dynamic>(
        _dio,
        AuthApiPaths.profileQuickSetup,
        data: request.toJson(),
        options: Options(
          headers: token != null ? {'Authorization': 'Bearer $token'} : null,
        ),
      );
      unwrapResultObj(envelope);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}
