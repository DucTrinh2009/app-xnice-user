import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_flow_notifier.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_input_field.dart';
import '../widgets/auth_page_layout.dart';

class RegisterFlowScreen extends ConsumerStatefulWidget {
  const RegisterFlowScreen({super.key});

  @override
  ConsumerState<RegisterFlowScreen> createState() => _RegisterFlowScreenState();
}

class _RegisterFlowScreenState extends ConsumerState<RegisterFlowScreen> {
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _handleNext() async {
    final notifier = ref.read(authFlowProvider.notifier);
    final state = ref.read(authFlowProvider);
    
    if (state.currentRegisterStep == 1) {
      // Verify OTP and proceed
      await ref.read(authProvider.notifier).register(
        email: state.email!,
        otpId: state.otpId ?? '',
        code: _otpController.text,
      );
      if (ref.read(authProvider).session != null) {
        notifier.nextRegisterStep();
      }
    } else if (state.currentRegisterStep == 2) {
      notifier.nextRegisterStep();
    } else {
      // Quick setup profile
      await ref.read(authProvider.notifier).quickSetupProfile(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        password: _passwordController.text,
      );
      if (mounted) context.go('/profile');
    }
  }

  void _handleSkip() {
    context.go('/profile');
  }

  @override
  Widget build(BuildContext context) {
    final flowState = ref.watch(authFlowProvider);
    final authState = ref.watch(authProvider);

    return AuthPageLayout(
      title: _getTitle(flowState.currentRegisterStep),
      subtitle: _getSubtitle(flowState.currentRegisterStep, flowState.email),
      onBack: () {
        if (flowState.currentRegisterStep > 1) {
          ref.read(authFlowProvider.notifier).prevRegisterStep();
        } else {
          context.pop();
        }
      },
      children: [
        // Teal Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: flowState.currentRegisterStep / 3,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF247F70)),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 40),
        _buildStepContent(flowState),
        const SizedBox(height: 40),
        AuthButton(
          text: flowState.currentRegisterStep == 3 ? 'Hoàn tất' : 'Tiếp tục',
          isLoading: authState.isLoading || flowState.isLoading,
          onPressed: _handleNext,
        ),
        if (flowState.currentRegisterStep == 3) ...[
          const SizedBox(height: 12),
          AuthButton(
            text: 'Thiết lập sau',
            type: AuthButtonType.secondary,
            onPressed: _handleSkip,
          ),
        ],
      ],
    );
  }

  String _getTitle(int step) {
    switch (step) {
      case 1: return 'Xác thực tài khoản';
      case 2: return 'Thông tin cá nhân';
      case 3: return 'Bảo mật tài khoản';
      default: return 'Đăng ký';
    }
  }

  String? _getSubtitle(int step, String? email) {
    if (step == 1) return 'Chúng tôi đã gửi mã OTP đến $email';
    if (step == 2) return 'Hãy cho chúng tôi biết tên của bạn';
    return 'Thiết lập mật khẩu để đăng nhập nhanh hơn';
  }

  Widget _buildStepContent(AuthFlowState state) {
    switch (state.currentRegisterStep) {
      case 1:
        return Column(
          children: [
            AuthInputField(
              label: 'Mã OTP',
              hintText: 'Nhập 6 chữ số',
              controller: _otpController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: AuthButton(
                text: state.otpResendCooldown > 0 
                    ? 'Gửi lại sau ${state.otpResendCooldown}s' 
                    : 'Gửi mã OTP',
                type: AuthButtonType.otp,
                enabled: state.otpResendCooldown == 0,
                onPressed: () => ref.read(authFlowProvider.notifier).sendOtp(purpose: 'register'),
              ),
            ),
          ],
        );
      case 2:
        return Column(
          children: [
            AuthInputField(
              label: 'Họ',
              hintText: 'Nhập họ của bạn',
              controller: _lastNameController,
            ),
            const SizedBox(height: 24),
            AuthInputField(
              label: 'Tên',
              hintText: 'Nhập tên của bạn',
              controller: _firstNameController,
            ),
          ],
        );
      case 3:
        return Column(
          children: [
            AuthInputField(
              label: 'Mật khẩu (Tùy chọn)',
              hintText: 'Tối thiểu 8 ký tự',
              controller: _passwordController,
              obscureText: true,
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
