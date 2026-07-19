import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_flow_notifier.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_input_field.dart';
import '../widgets/auth_page_layout.dart';

class LoginCredentialScreen extends ConsumerStatefulWidget {
  const LoginCredentialScreen({super.key});

  @override
  ConsumerState<LoginCredentialScreen> createState() => _LoginCredentialScreenState();
}

class _LoginCredentialScreenState extends ConsumerState<LoginCredentialScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final flowState = ref.read(authFlowProvider);
    final email = flowState.email!;
    
    if (_tabController.index == 0) {
      await ref.read(authProvider.notifier).loginWithPassword(email, _passwordController.text);
    } else {
      await ref.read(authProvider.notifier).loginWithOtp(
        email: email,
        otpId: flowState.otpId ?? '',
        code: _otpController.text,
      );
    }

    if (mounted) {
      final authState = ref.read(authProvider);
      if (authState.session != null) {
        context.go('/profile');
      }
    }
  }

  void _handleSendOtp() {
    ref.read(authFlowProvider.notifier).sendOtp(purpose: 'login');
  }

  @override
  Widget build(BuildContext context) {
    final flowState = ref.watch(authFlowProvider);
    final authState = ref.watch(authProvider);

    return AuthPageLayout(
      title: 'Đăng nhập',
      subtitle: flowState.email,
      onBack: () => context.pop(),
      children: [
        Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSwatch().copyWith(secondary: Colors.transparent),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: const UnderlineTabIndicator(
              borderSide: BorderSide(width: 2.5, color: Color(0xFF247F70)), // DU.LOG.TAB.IND.H
              insets: EdgeInsets.symmetric(horizontal: 16),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: const Color(0xFF247F70),
            unselectedLabelColor: const Color(0xFF8B959E),
            labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            dividerColor: Colors.transparent, // No grey bg/line
            tabs: const [
              Tab(text: 'Mật khẩu'),
              Tab(text: 'Mã OTP'),
            ],
          ),
        ),
        const SizedBox(height: 40),
        IndexedStack(
          index: _tabController.index,
          children: [
            // Password Tab
            Column(
              children: [
                AuthInputField(
                  label: 'Mật khẩu',
                  hintText: 'Nhập mật khẩu của bạn',
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      size: 20,
                      color: const Color(0xFF8B959E),
                    ),
                    onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                  ),
                ),
              ],
            ),
            // OTP Tab
            Column(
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
                    text: flowState.otpResendCooldown > 0 
                        ? 'Gửi lại sau ${flowState.otpResendCooldown}s' 
                        : 'Gửi mã OTP',
                    type: AuthButtonType.otp,
                    enabled: flowState.otpResendCooldown == 0,
                    onPressed: _handleSendOtp,
                  ),
                ),
              ],
            ),
          ],
        ),
        // Force redraw on tab change for IndexedStack
        ListenableBuilder(
          listenable: _tabController,
          builder: (context, _) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 32),
        AuthButton(
          text: 'Đăng nhập',
          isLoading: authState.isLoading || flowState.isLoading,
          onPressed: _handleLogin,
        ),
      ],
    );
  }
}
