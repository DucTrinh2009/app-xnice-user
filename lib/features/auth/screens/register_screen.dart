import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../constants/auth_api_paths.dart';
import '../providers/auth_dependencies.dart';
import '../providers/auth_notifier.dart';
import '../models/auth_models.dart';
import '../widgets/otp_input.dart';

const _xniceAccent = AppColors.accent;

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  int _step = 1;
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _error;
  String? _otpId;
  int _resendCooldown = 60;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);

  String _mapError(ApiException e) {
    final code = e.errorCode ?? '';
    if (code.contains('EMAIL_EXISTS') ||
        code.contains('ACCOUNT_ALREADY_EXISTS')) {
      return 'Email đã được sử dụng';
    }
    if (code.contains('OTP_INVALID')) return 'Mã OTP không đúng';
    if (code.contains('OTP_NOT_SENT')) return 'Vui lòng gửi lại mã';
    return 'Có lỗi xảy ra, vui lòng thử lại';
  }

  Future<void> _step1Continue() async {
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() => _error = 'Email không hợp lệ');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final api = await ref.read(authApiServiceProvider.future);
      final lookup = await api.lookupByEmail(email);
      if (lookup.found) {
        setState(() {
          _error = 'Email đã được sử dụng';
          _isLoading = false;
        });
        return;
      }
      final otp = await api.sendOtp(email: email, purpose: 'register');
      setState(() {
        _otpId = otp.otpId;
        _resendCooldown = otp.resendCooldownSeconds;
        _step = 2;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      setState(() {
        _error = _mapError(e);
        _isLoading = false;
      });
    }
  }

  Future<void> _resendOtp() async {
    final api = await ref.read(authApiServiceProvider.future);
    final otp = await api.sendOtp(
      email: _emailController.text.trim(),
      purpose: 'register',
    );
    setState(() => _otpId = otp.otpId);
  }

  Future<void> _step2Complete(String code) async {
    if (_otpId == null) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final api = await ref.read(authApiServiceProvider.future);
      final result = await api.register(
        email: _emailController.text.trim(),
        otpId: _otpId!,
        code: code,
      );
      await ref.read(authProvider.notifier).setSession(result);
      setState(() {
        _step = 3;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      setState(() {
        _error = _mapError(e);
        _isLoading = false;
      });
    }
  }

  Future<void> _step3Finish({required bool skip}) async {
    if (skip) {
      final config = await ref.read(appConfigStorageProvider.future);
      await config.setRegisterProfileSetupPending(true);
      if (mounted) context.go('/profile');
      return;
    }

    // UI labels: "Họ" → lastName, "Tên" → firstName (parity onice-web).
    final familyName = _firstNameController.text.trim();
    final givenName = _lastNameController.text.trim();
    if (familyName.isEmpty || givenName.isEmpty) {
      setState(() => _error = 'Vui lòng nhập họ và tên');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final api = await ref.read(authApiServiceProvider.future);
      await api.quickSetupProfile(
        CustomerProfileQuickSetupRequest(
          firstName: givenName,
          lastName: familyName,
          phoneCode: defaultCustomerPhoneCountryCode,
          phone:
              _phoneController.text.trim().isEmpty
                  ? null
                  : _phoneController.text.trim(),
          password: _passwordController.text,
        ),
      );
      final config = await ref.read(appConfigStorageProvider.future);
      await config.setRegisterProfileSetupPending(false);
      if (mounted) context.go('/profile');
    } on ApiException catch (e) {
      setState(() {
        _error = _mapError(e);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Đăng ký ($_step/3)'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_step > 1) {
              setState(() => _step -= 1);
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.brandSoft,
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
                  Text('Tạo tài khoản để đặt lịch nhanh hơn'),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      value: _step / 3,
                      color: AppColors.brand,
                      backgroundColor: Colors.white,
                    ),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  if (_step == 1) ...[
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _xniceAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _isLoading ? null : _step1Continue,
                      child:
                          _isLoading
                              ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                              : const Text('Tiếp tục'),
                    ),
                  ],
                  if (_step == 2) ...[
                    Text('Xác thực OTP — ${_emailController.text}'),
                    const SizedBox(height: 16),
                    OtpInput(
                      onCompleted: _step2Complete,
                      onResend: _resendOtp,
                      errorMessage: _error,
                      resendCooldownSeconds: _resendCooldown,
                    ),
                  ],
                  if (_step == 3) ...[
                    TextField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(labelText: 'Họ'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(labelText: 'Tên'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Số điện thoại',
                        prefixText: '$defaultCustomerPhoneCountryCode ',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Mật khẩu'),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _xniceAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed:
                          _isLoading ? null : () => _step3Finish(skip: false),
                      child: const Text('Hoàn tất'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: AppColors.brand),
                      onPressed:
                          _isLoading ? null : () => _step3Finish(skip: true),
                      child: const Text('Bỏ qua, thiết lập sau'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
