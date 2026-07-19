import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_models.dart';
import '../services/auth_api_service.dart';
import 'auth_dependencies.dart';

enum AuthFlowStep { emailCheck, credential, register, profileSetup }

class AuthFlowState {
  const AuthFlowState({
    this.step = AuthFlowStep.emailCheck,
    this.email,
    this.checkResult,
    this.isLoading = false,
    this.error,
    this.anonymousToken,
    this.otpId,
    this.otpResendCooldown = 0,
    this.currentRegisterStep = 1,
  });

  final AuthFlowStep step;
  final String? email;
  final AccountCheckResult? checkResult;
  final bool isLoading;
  final String? error;
  final String? anonymousToken;
  final String? otpId;
  final int otpResendCooldown;
  final int currentRegisterStep;

  AuthFlowState copyWith({
    AuthFlowStep? step,
    String? email,
    AccountCheckResult? checkResult,
    bool? isLoading,
    String? error,
    String? anonymousToken,
    String? otpId,
    int? otpResendCooldown,
    int? currentRegisterStep,
    bool clearError = false,
  }) {
    return AuthFlowState(
      step: step ?? this.step,
      email: email ?? this.email,
      checkResult: checkResult ?? this.checkResult,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      anonymousToken: anonymousToken ?? this.anonymousToken,
      otpId: otpId ?? this.otpId,
      otpResendCooldown: otpResendCooldown ?? this.otpResendCooldown,
      currentRegisterStep: currentRegisterStep ?? this.currentRegisterStep,
    );
  }
}

class AuthFlowNotifier extends AutoDisposeNotifier<AuthFlowState> {
  Timer? _cooldownTimer;

  @override
  AuthFlowState build() {
    ref.onDispose(() => _cooldownTimer?.cancel());
    // DU.FLW.CHK.INIT: Entry -> Load Anonymous Token
    _loadAnonymousToken();
    return const AuthFlowState();
  }

  Future<AuthApiService> get _api => ref.read(authApiServiceProvider.future);

  Future<void> _loadAnonymousToken() async {
    try {
      final api = await _api;
      final result = await api.getAnonymousToken();
      state = state.copyWith(anonymousToken: result.accessToken);
    } catch (_) {
      // Silent fail for anon token
    }
  }

  Future<void> checkEmail(String email) async {
    // DU.FLW.CHK.VAL: Validate Email Regex
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      state = state.copyWith(error: 'Email không hợp lệ');
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final api = await _api;
      final result = await api.checkAccount(email);
      // DU.FLW.CHK.EXIST & DU.FLW.CHK.NEW
      state = state.copyWith(
        isLoading: false,
        email: email,
        checkResult: result,
        step: result.exists ? AuthFlowStep.credential : AuthFlowStep.register,
        currentRegisterStep: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> sendOtp({required String purpose}) async {
    if (state.email == null) return;
    if (state.otpResendCooldown > 0) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final api = await _api;
      final result = await api.sendOtp(email: state.email!, purpose: purpose);
      state = state.copyWith(
        isLoading: false,
        otpId: result.otpId,
        otpResendCooldown: result.resendCooldownSeconds,
      );
      _startCooldownTimer();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.otpResendCooldown > 0) {
        state = state.copyWith(otpResendCooldown: state.otpResendCooldown - 1);
      } else {
        timer.cancel();
      }
    });
  }

  void nextRegisterStep() {
    if (state.currentRegisterStep < 3) {
      state = state.copyWith(currentRegisterStep: state.currentRegisterStep + 1);
    }
  }

  void prevRegisterStep() {
    if (state.currentRegisterStep > 1) {
      state = state.copyWith(currentRegisterStep: state.currentRegisterStep - 1);
    }
  }

  void reset() {
    state = const AuthFlowState();
  }

  void moveToStep(AuthFlowStep step) {
    state = state.copyWith(step: step);
  }
}

final authFlowProvider =
    AutoDisposeNotifierProvider<AuthFlowNotifier, AuthFlowState>(
        AuthFlowNotifier.new);
