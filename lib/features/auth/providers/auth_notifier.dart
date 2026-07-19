import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/storage/customer_session_storage.dart';
import '../models/auth_models.dart';
import '../services/auth_api_service.dart';
import 'auth_dependencies.dart';

class AuthState {
  const AuthState({
    this.session,
    this.isLoading = false,
    this.errorCode,
    this.initialized = false,
  });

  final CustomerAuthLoginResult? session;
  final bool isLoading;
  final String? errorCode;
  final bool initialized;

  bool get isLoggedIn => session != null;

  AuthState copyWith({
    CustomerAuthLoginResult? session,
    bool clearSession = false,
    bool? isLoading,
    String? errorCode,
    bool clearError = false,
    bool? initialized,
  }) {
    return AuthState(
      session: clearSession ? null : (session ?? this.session),
      isLoading: isLoading ?? this.isLoading,
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      initialized: initialized ?? this.initialized,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  CustomerSessionStorage get _sessionStorage =>
      ref.read(customerSessionStorageProvider);

  Future<AuthApiService> get _api async =>
      ref.read(authApiServiceProvider.future);

  Future<void> initialize() async {
    if (state.initialized) return;
    final session = await _sessionStorage.loadSession();
    state = state.copyWith(
      session: session,
      initialized: true,
      clearSession: session == null,
    );
  }

  Future<void> loginWithPassword(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final api = await _api;
      final result = await api.loginWithPassword(email: email, password: password);
      await _persistSession(result);
      state = state.copyWith(session: result, isLoading: false, clearError: true);
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorCode: e.errorCode ?? 'LOGIN_FAILED',
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, errorCode: 'LOGIN_FAILED');
    }
  }

  Future<void> loginWithOtp({
    required String email,
    required String otpId,
    required String code,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final api = await _api;
      final result = await api.loginWithOtp(
        email: email,
        otpId: otpId,
        code: code,
      );
      await _persistSession(result);
      state = state.copyWith(session: result, isLoading: false, clearError: true);
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorCode: e.errorCode ?? 'OTP_LOGIN_FAILED',
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, errorCode: 'OTP_LOGIN_FAILED');
    }
  }

  Future<void> setSession(CustomerAuthLoginResult session) async {
    await _persistSession(session);
    state = state.copyWith(session: session, clearError: true);
  }

  Future<void> logout() async {
    await _sessionStorage.clearToken();
    state = state.copyWith(clearSession: true, clearError: true);
  }

  Future<void> register({
    required String email,
    required String otpId,
    required String code,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final api = await _api;
      final result = await api.register(
        email: email,
        otpId: otpId,
        code: code,
      );
      await _persistSession(result);
      state = state.copyWith(session: result, isLoading: false, clearError: true);
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorCode: e.errorCode ?? 'REGISTER_FAILED',
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, errorCode: 'REGISTER_FAILED');
    }
  }

  Future<void> quickSetupProfile({
    required String firstName,
    required String lastName,
    String? password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final api = await _api;
      await api.quickSetupProfile(
        CustomerProfileQuickSetupRequest(
          firstName: firstName,
          lastName: lastName,
          password: password,
        ),
      );
      state = state.copyWith(isLoading: false, clearError: true);
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorCode: e.errorCode ?? 'SETUP_FAILED',
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, errorCode: 'SETUP_FAILED');
    }
  }

  Future<void> _persistSession(CustomerAuthLoginResult result) async {
    await _sessionStorage.saveSession(result);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
