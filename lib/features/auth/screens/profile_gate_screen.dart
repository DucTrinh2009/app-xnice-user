import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/safe_screen_body.dart';
import '../providers/auth_notifier.dart';
import 'login_screen.dart';
import '../../profile/screens/profile_screen.dart';

class ProfileGateScreen extends ConsumerWidget {
  const ProfileGateScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    if (!auth.initialized) {
      return const SafeScreenBody(
        bottom: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.isLoggedIn) {
      return SafeScreenBody(
        bottom: false,
        child: ProfileScreen(initialTab: initialTab),
      );
    }

    return const SafeScreenBody(
      bottom: false,
      child: LoginScreen(),
    );
  }
}
