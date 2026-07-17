import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xnice/xnice_app_list_card.dart';
import '../../../core/widgets/xnice/xnice_icon_button.dart';
import '../../../core/widgets/xnice/xnice_toast.dart';
import '../../booking/providers/booking_dependencies.dart';

class XNiceMyScreen extends ConsumerWidget {
  const XNiceMyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(customerProfileProvider).valueOrNull;
    final displayName = profile?.displayName ?? 'Minh Anh';
    final verifiedText =
        profile?.email?.isNotEmpty == true
            ? 'Đã xác thực · ${profile!.email}'
            : 'Tài khoản đã xác thực';
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Tôi',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  XNiceIconButton(
                    icon: Icons.notifications_none_rounded,
                    showDot: true,
                    onTap:
                        () => showXNiceToast(context, 'Bạn có thông báo mới'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.brand,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              verifiedText,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.muted,
                      size: 18,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Của tôi',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 30 / 2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              XNiceAppListCard(
                items: [
                  XNiceAppListItem(
                    icon: Icons.favorite_border_rounded,
                    title: 'Chuyên viên đã lưu',
                    subtitle: '3 Chuyên viên',
                    onTap:
                        () => showXNiceToast(context, 'Mở chuyên viên đã lưu'),
                  ),
                  XNiceAppListItem(
                    icon: Icons.location_on_outlined,
                    title: 'Địa điểm đã lưu',
                    subtitle: '5 Địa điểm',
                    onTap: () => showXNiceToast(context, 'Mở địa điểm đã lưu'),
                  ),
                  XNiceAppListItem(
                    icon: Icons.help_outline,
                    title: 'Trợ giúp & hỗ trợ',
                    subtitle: 'Gửi phản hồi hoặc tìm câu trả lời',
                    onTap: () => showXNiceToast(context, 'Mở trung tâm hỗ trợ'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
