import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../booking/providers/booking_dependencies.dart';
import '../../home/mock/xnice_home_mock_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xnice/xnice_app_list_card.dart';
import '../../../core/widgets/xnice/xnice_icon_button.dart';
import '../../../core/widgets/xnice/xnice_toast.dart';

class XNiceAppointmentsScreen extends ConsumerWidget {
  const XNiceAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(customerUpcomingBookingsProvider).valueOrNull;
    final nextBooking = upcoming?.isNotEmpty == true ? upcoming!.first : null;
    final title = nextBooking?.statusName ?? XNiceHomeMockData.upcoming.title;
    final meta =
        nextBooking == null
            ? XNiceHomeMockData.upcoming.meta
            : '${nextBooking.startTimeLocal} · ${nextBooking.branchDisplayName}';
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
                      'Lịch hẹn',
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
                        () => showXNiceToast(
                          context,
                          'Bạn có 1 lịch hẹn sắp tới',
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.brandSoft),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.brandSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            'THỨ BẢY',
                            style: TextStyle(
                              color: AppColors.brand,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '04',
                            style: TextStyle(
                              color: AppColors.brandDark,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ĐÃ XÁC NHẬN',
                            style: TextStyle(
                              color: AppColors.brand,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            title,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            meta,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.brandSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: AppColors.brand,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Dễ quản lý hơn trên xNice App',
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
                    icon: Icons.calendar_today_outlined,
                    title: 'Lịch sử Lịch hẹn',
                    subtitle: 'Xem Dịch vụ đã sử dụng và đặt lại thuận tiện',
                    onTap: () => showXNiceToast(context, 'Mở lịch sử lịch hẹn'),
                  ),
                  XNiceAppListItem(
                    icon: Icons.favorite_border_rounded,
                    title: 'Đã lưu',
                    subtitle: 'Dịch vụ, Chuyên viên và Địa điểm yêu thích',
                    onTap: () => showXNiceToast(context, 'Mở danh sách đã lưu'),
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
