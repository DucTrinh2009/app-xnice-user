import 'package:intl/intl.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../branch/models/branch_detail_models.dart';
import '../../branch/models/branch_service_list_models.dart';
import '../../branch/widgets/shop_appointment_sheet.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../models/onice_book_models.dart';
import '../providers/booking_session_provider.dart';
import '../widgets/booking_step_scaffold.dart';

const _xniceCyan = Color(0xFF00B8D9);
const _xniceCyanSoft = Color(0xFFE6F9FC);
const _parityGreen = Color(0xFF16A34A);

class BookingServiceStepScreen extends ConsumerStatefulWidget {
  const BookingServiceStepScreen({super.key});

  @override
  ConsumerState<BookingServiceStepScreen> createState() =>
      _BookingServiceStepScreenState();
}

class _BookingServiceStepScreenState
    extends ConsumerState<BookingServiceStepScreen> {
  bool _loadingSheet = false;

  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('booking', key) ?? key;
  }

  Future<void> _openAddServiceSheet(OniceBookBranch branch) async {
    setState(() => _loadingSheet = true);
    try {
      final api = await ref.read(branchApiServiceProvider.future);
      final detail = await api.getBranchInfo(
        BranchInfoLookup.byId(id: branch.id),
      );
      final services = await api.getBranchServices(branch.id);
      if (!mounted) return;
      showShopAppointmentSheet(
        context,
        branch: detail,
        groups: groupBranchServices(services.items),
        appendOnly: true,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Không tải được dịch vụ')));
      }
    } finally {
      if (mounted) setState(() => _loadingSheet = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(bookingSessionProvider);
    if (!session.hasBranch) {
      return BookingStepScaffold(
        title: _t('stepService.sectionTitle'),
        step: 1,
        totalSteps: 4,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_t('stepService.emptyBookedList')),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Về trang chủ'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final total = session.totalPrice;
    final branch = session.branch!;

    return BookingStepScaffold(
      title: branch.displayName,
      step: 1,
      totalSteps: 4,
      onNext: session.hasServices ? () => context.go('/booking/staff') : null,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, _xniceCyanSoft],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _xniceCyan.withValues(alpha: 0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dịch vụ đặt hẹn',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Chọn thêm hoặc bớt dịch vụ để khớp với thời lượng và giá cuối cùng.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.navy.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _xniceCyan.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _t('stepService.sectionTitle'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: _xniceCyan),
                  onPressed:
                      _loadingSheet ? null : () => _openAddServiceSheet(branch),
                  icon:
                      _loadingSheet
                          ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.add_circle_outline, size: 18),
                  label: Text(_t('stepService.addService')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (session.services.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text(_t('stepService.emptyBookedList'))),
            )
          else
            ...session.services.map(
              (s) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _xniceCyan.withValues(alpha: 0.12)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _parityGreen.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: _parityGreen,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.navy.withValues(alpha: 0.45),
                      ),
                      onPressed:
                          () => ref
                              .read(bookingSessionProvider.notifier)
                              .removeService(s.id),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (s.groupName != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                s.groupName!,
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.navy.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            '${currency.format(s.price)} · ${s.durationMinutes} phút',
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navy, Color(0xFF0E3A4A)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: DefaultTextStyle(
              style: const TextStyle(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tổng: ${currency.format(total)}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text('Thời lượng: ${session.totalDurationMinutes} phút'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
