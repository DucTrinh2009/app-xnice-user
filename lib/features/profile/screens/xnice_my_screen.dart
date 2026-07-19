import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xnice/xnice_app_list_card.dart';
import '../../../core/widgets/xnice/xnice_toast.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../booking/providers/booking_dependencies.dart';

class XNiceMyScreen extends ConsumerWidget {
  const XNiceMyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profile = ref.watch(customerProfileProvider).valueOrNull;
    
    final displayName = profile?.displayName ?? authState.session?.user.userName ?? 'Khách hàng';
    final emailText = profile?.email ?? authState.session?.user.email ?? 'Chưa cập nhật email';

    final statusBarHeight = MediaQuery.of(context).padding.top;
    final headerHeight = statusBarHeight + 84.0; // DU.ACC.HDR.H
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFB), // DU.CLR.BG
      body: Column(
        children: [
          // Header with Gradient - DU.ACC.HDR.BG
          Container(
            height: headerHeight,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.8, -1.0), // Approx 145deg
                end: Alignment(0.8, 1.0),
                colors: [
                  Color(0xFF84CFA6),
                  Color(0xFF247F70),
                  Color(0xFF1A6356),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
            padding: EdgeInsets.fromLTRB(24, statusBarHeight + 14, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Avatar with Ring - DU.ACC.AVT.RING
                Container(
                  width: 56.0,
                  height: 56.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.45),
                      width: 2.0,
                    ),
                  ),
                  child: ClipOval(
                    child: profile?.avatar != null 
                      ? Image.network(profile!.avatar!, fit: BoxFit.cover)
                      : Container(
                          color: Colors.white.withOpacity(0.2),
                          child: const Icon(Icons.person, color: Colors.white, size: 30),
                        ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18, // DU.ACC.NAME.S
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        emailText,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.82), // DU.ACC.MAIL.C
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined, color: Colors.white),
                  onPressed: () => showXNiceToast(context, 'Cài đặt'),
                ),
              ],
            ),
          ),
          // Sub-Tabs - DU.ACC.TAB.BG
          Container(
            height: 48.0,
            width: double.infinity,
            color: const Color(0xFFF8FAFB),
            child: Row(
              children: [
                _buildTab('Hoạt động', true),
                _buildTab('Lịch hẹn', false),
                _buildTab('Tài khoản', false),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE8ECEF)), // DU.CLR.BORDER
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dịch vụ của tôi',
                    style: TextStyle(
                      color: Color(0xFF2B333E),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16), // DU.ACC.FORM.GAP
                  XNiceAppListCard(
                    items: [
                      XNiceAppListItem(
                        icon: Icons.history_rounded,
                        title: 'Lịch sử sử dụng',
                        subtitle: 'Xem lại các dịch vụ đã dùng',
                        onTap: () => showXNiceToast(context, 'Tính năng đang phát triển'),
                      ),
                      XNiceAppListItem(
                        icon: Icons.card_giftcard_rounded,
                        title: 'Ưu đãi & Voucher',
                        subtitle: 'Bạn có 2 mã giảm giá mới',
                        onTap: () => showXNiceToast(context, 'Tính năng đang phát triển'),
                      ),
                      XNiceAppListItem(
                        icon: Icons.logout_rounded,
                        title: 'Đăng xuất',
                        subtitle: 'Thoát khỏi tài khoản hiện tại',
                        onTap: () async {
                          await ref.read(authProvider.notifier).logout();
                          if (context.mounted) context.go('/auth/check');
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, bool active) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: active ? const Border(
            bottom: BorderSide(color: Color(0xFF247F70), width: 2.5), // DU.LOG.TAB.IND.H
          ) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF2B333E) : const Color(0x992B333E), // DU.ACC.TAB.TXT.I
            fontSize: 14,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
