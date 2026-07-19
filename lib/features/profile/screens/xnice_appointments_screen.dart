import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../booking/providers/booking_dependencies.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xnice/xnice_icon_button.dart';
import '../../../core/widgets/xnice/xnice_toast.dart';
import '../../../core/widgets/xnice/xnice_loading_skeleton.dart';
import '../widgets/profile_booking_list_card.dart';

class XNiceAppointmentsScreen extends ConsumerWidget {
  const XNiceAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(customerHistoryBookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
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
                          'Tính năng thông báo đang được cập nhật',
                        ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: historyAsync.when(
                loading: () => const _LoadingList(),
                error:
                    (e, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Lỗi tải lịch hẹn: $e',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ),
                data: (items) {
                  if (items.isEmpty) {
                    return const _EmptyState();
                  }
                  return RefreshIndicator(
                    onRefresh:
                        () => ref.refresh(
                          customerHistoryBookingsProvider.future,
                        ),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return ProfileBookingListCard(booking: items[index]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 64,
              color: AppColors.line,
            ),
            const SizedBox(height: 16),
            const Text(
              'Bạn chưa có lịch hẹn nào.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 200,
              child: FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Khám phá ngay'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return const XNiceListLoadingSkeleton(itemCount: 3, showHeader: false);
  }
}
