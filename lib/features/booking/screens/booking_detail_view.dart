import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../models/onice_book_models.dart';

class BookingDetailView extends StatelessWidget {
  const BookingDetailView({
    super.key,
    required this.booking,
    this.onCancel,
    this.onRebook,
  });

  final BookingInfoForUser booking;
  final VoidCallback? onCancel;
  final VoidCallback? onRebook;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.brandSoft,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.brand.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.branchDisplayName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text('Mã: ${booking.code}'),
              Text('Trạng thái: ${booking.statusName}'),
              Text('${booking.scheduledDate} · ${booking.startTimeLocal}'),
              if (booking.representativeStaffName != null)
                Text('Nhân viên: ${booking.representativeStaffName}'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Dịch vụ',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        ...booking.serviceLines.map(
          (l) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.navy.withValues(alpha: 0.06)),
            ),
            child: ListTile(
              title: Text(l.displayName),
              subtitle: Text('${l.durationMinutes} phút'),
              trailing: Text(
                currency.format(l.unitPrice),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        if (booking.customerNote != null) ...[
          const SizedBox(height: 8),
          Text('Ghi chú: ${booking.customerNote}'),
        ],
        if (onCancel != null) ...[
          const SizedBox(height: 24),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              side: const BorderSide(color: AppColors.line),
            ),
            onPressed: onCancel,
            child: const Text('Hủy lịch'),
          ),
        ],
        if (onRebook != null) ...[
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
            onPressed: onRebook,
            child: const Text('Đặt lại'),
          ),
        ],
      ],
    );
  }
}
