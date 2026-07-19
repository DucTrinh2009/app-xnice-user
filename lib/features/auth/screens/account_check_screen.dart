import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_flow_notifier.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_input_field.dart';
import '../widgets/auth_page_layout.dart';

class AccountCheckScreen extends ConsumerStatefulWidget {
  const AccountCheckScreen({super.key});

  @override
  ConsumerState<AccountCheckScreen> createState() => _AccountCheckScreenState();
}

class _AccountCheckScreenState extends ConsumerState<AccountCheckScreen> {
  final TextEditingController _emailController = TextEditingController();

  void _handleSubmit() async {
    final email = _emailController.text.trim();
    await ref.read(authFlowProvider.notifier).checkEmail(email);
    
    if (mounted) {
      final state = ref.read(authFlowProvider);
      if (state.error == null) {
        if (state.step == AuthFlowStep.credential) {
          context.push('/auth/credential');
        } else if (state.step == AuthFlowStep.register) {
          context.push('/auth/register');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authFlowProvider);

    return AuthPageLayout(
      title: 'Chào mừng bạn', // Large Title
      subtitle: 'Nhập email để bắt đầu khám phá OnNice',
      children: [
        AuthInputField(
          label: 'Email',
          hintText: 'example@email.com',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          errorText: state.error,
          enabled: !state.isLoading,
        ),
        const SizedBox(height: 32),
        AuthButton(
          text: 'Tiếp tục',
          isLoading: state.isLoading,
          onPressed: _handleSubmit,
        ),
      ],
    );
  }
}
