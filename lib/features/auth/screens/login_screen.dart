import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/auth_dependencies.dart';
import '../providers/auth_notifier.dart';
import '../widgets/otp_input.dart';

const _xniceCyan = Color(0xFF00B8D9);
const _xniceCyanSoft = Color(0xFFE6F9FC);

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _emailPasswordController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailOtpController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _otpError;
  bool _obscurePassword = true;
  bool _otpSent = false;
  String? _otpId;
  int _resendCooldown = 60;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailPasswordController.dispose();
    _passwordController.dispose();
    _emailOtpController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);

  String _mapError(String? code, {required bool passwordTab}) {
    if (passwordTab &&
        (code == null || code.contains('404') || code.contains('500'))) {
      return 'Dịch vụ chưa khả dụng';
    }
    switch (code) {
      case 'AUTH.INVALID_CREDENTIALS':
        return 'Email hoặc mật khẩu không đúng';
      case 'OTP_INVALID':
      case 'OTP.OTP_INVALID':
        return 'Mã OTP không đúng';
      case 'OTP_NOT_SENT':
        return 'Vui lòng gửi lại mã';
      default:
        return passwordTab ? 'Dịch vụ chưa khả dụng' : 'Đăng nhập thất bại';
    }
  }

  Future<void> _loginPassword() async {
    final email = _emailPasswordController.text.trim();
    final password = _passwordController.text;
    setState(() {
      _emailError =
          email.isEmpty || !_isValidEmail(email) ? 'Email không hợp lệ' : null;
      _passwordError = password.isEmpty ? 'Vui lòng nhập mật khẩu' : null;
    });
    if (_emailError != null || _passwordError != null) return;

    await ref.read(authProvider.notifier).loginWithPassword(email, password);
    final auth = ref.read(authProvider);
    if (auth.isLoggedIn && mounted) return;
    if (mounted) {
      setState(() {
        _passwordError = _mapError(auth.errorCode, passwordTab: true);
      });
    }
  }

  Future<void> _sendOtp() async {
    final email = _emailOtpController.text.trim();
    if (email.isEmpty || !_isValidEmail(email)) {
      setState(() => _emailError = 'Email không hợp lệ');
      return;
    }
    setState(() {
      _emailError = null;
      _otpError = null;
    });

    try {
      final api = await ref.read(authApiServiceProvider.future);
      final result = await api.sendOtp(email: email, purpose: 'login');
      setState(() {
        _otpSent = true;
        _otpId = result.otpId;
        _resendCooldown = result.resendCooldownSeconds;
      });
    } on ApiException catch (e) {
      setState(() => _otpError = _mapError(e.errorCode, passwordTab: false));
    }
  }

  Future<void> _loginOtp(String code) async {
    final email = _emailOtpController.text.trim();
    if (_otpId == null) {
      setState(() => _otpError = 'Vui lòng gửi mã OTP trước');
      return;
    }
    await ref
        .read(authProvider.notifier)
        .loginWithOtp(email: email, otpId: _otpId!, code: code);
    final auth = ref.read(authProvider);
    if (!auth.isLoggedIn && mounted) {
      setState(() => _otpError = _mapError(auth.errorCode, passwordTab: false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final isLoading = auth.isLoading;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _xniceCyanSoft,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'xNice',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Đăng nhập để quản lý lịch hẹn của bạn',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                TabBar(
                  controller: _tabController,
                  labelColor: _xniceCyan,
                  indicatorColor: _xniceCyan,
                  tabs: const [Tab(text: 'Mật khẩu'), Tab(text: 'OTP Email')],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: _tabController.index == 0 ? 280 : 360,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPasswordTab(isLoading),
                      _buildOtpTab(isLoading),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: _xniceCyan),
            onPressed: () => context.push('/register'),
            child: const Text('Chưa có tài khoản? Đăng ký'),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordTab(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _emailPasswordController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Email',
            errorText: _emailError,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Mật khẩu',
            errorText: _passwordError,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed:
                  () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _xniceCyan,
            foregroundColor: Colors.white,
          ),
          onPressed: isLoading ? null : _loginPassword,
          child:
              isLoading
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Text('Đăng nhập'),
        ),
      ],
    );
  }

  Widget _buildOtpTab(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _emailOtpController,
          keyboardType: TextInputType.emailAddress,
          enabled: !_otpSent,
          decoration: InputDecoration(
            labelText: 'Email',
            errorText: _emailError,
          ),
        ),
        const SizedBox(height: 12),
        if (!_otpSent)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _xniceCyan,
              foregroundColor: Colors.white,
            ),
            onPressed: isLoading ? null : _sendOtp,
            child: const Text('Gửi mã OTP'),
          )
        else ...[
          OtpInput(
            onCompleted: _loginOtp,
            onResend: _sendOtp,
            errorMessage: _otpError,
            resendCooldownSeconds: _resendCooldown,
          ),
        ],
      ],
    );
  }
}
