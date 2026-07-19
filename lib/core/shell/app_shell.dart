import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_notifier.dart';
import '../theme/app_colors.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static int indexForLocation(String location) {
    if (location.startsWith('/service')) return 0;
    if (location.startsWith('/search')) return 1;
    if (location.startsWith('/appointments')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 2;
  }

  Future<void> _onTap(BuildContext context, int index, WidgetRef ref) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final isLoggedIn = ref.read(authProvider).isLoggedIn;

    switch (index) {
      case 0:
        context.go('/service');
        return;
      case 1:
        context.go('/search');
        return;
      case 2:
        context.go('/');
        return;
      case 3:
        if (!isLoggedIn) {
          context.push('/auth/check');
          return;
        }
        context.go('/appointments');
        return;
      case 4:
        if (!isLoggedIn) {
          context.push('/auth/check');
          return;
        }
        context.go('/profile');
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final currentIndex = indexForLocation(location);
    final isLoggedIn = ref.watch(authProvider).isLoggedIn;

    final items = [
      _NavItem(
        'Dịch vụ',
        Icons.grid_view_outlined,
        Icons.grid_view_rounded,
      ),
      _NavItem('Tìm kiếm', Icons.search_rounded, Icons.search_rounded),
      _NavItem('Khám phá', Icons.explore_outlined, Icons.explore_rounded),
      _NavItem(
        'Lịch hẹn',
        Icons.calendar_today_outlined,
        Icons.calendar_today,
      ),
      _NavItem(
        'Tài khoản',
        isLoggedIn ? Icons.manage_accounts_outlined : Icons.person_outline,
        isLoggedIn ? Icons.manage_accounts_rounded : Icons.person,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ColoredBox(color: AppColors.bg, child: child),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Container(
          height: 74,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x47000000), // rgba(0,0,0,0.28)
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    selected: currentIndex == i,
                    onTap: () => _onTap(context, i, ref),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelColor =
        selected ? AppColors.primary : const Color(0xFF6F7698);
    final iconColor = selected ? Colors.white : const Color(0xFF6F7698);
    final icon = selected ? item.activeIcon : item.icon;

    if (item.label == 'Khám phá') {
      return Transform.translate(
        offset: const Offset(0, -10),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 72,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44, // Match h-11 w-11
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.45), // Match rgba(198,68,80,0.45)
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.explore_rounded, size: 22, color: Colors.white),
                ),
                const SizedBox(height: 4),
                _NavLabel(
                  label: item.label,
                  color: selected ? AppColors.primary : const Color(0xFFF6816F), // Brand Coral 200
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  useFittedBox: false,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 28,
              decoration: BoxDecoration(
                color: selected ? AppColors.brand : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(height: 2),
            _NavLabel(
              label: item.label,
              color: labelColor,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              fontSize: 12,
              useFittedBox: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLabel extends StatelessWidget {
  const _NavLabel({
    required this.label,
    required this.color,
    required this.fontWeight,
    this.fontSize = 11,
    this.useFittedBox = true,
  });

  final String label;
  final Color color;
  final FontWeight fontWeight;
  final double fontSize;
  final bool useFittedBox;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: fontSize,
        height: 1.1,
        color: color,
        fontWeight: fontWeight,
      ),
    );
    if (!useFittedBox) {
      return text;
    }
    return Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: text,
      ),
    );
  }
}
