import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import 'package:onice_user_app/features/booking/lib/booking_qr_url.dart';
import '../providers/booking_session_provider.dart';

class BookingSuccessScreen extends ConsumerWidget {
  const BookingSuccessScreen({super.key});

  String _t(BuildContext context, String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('booking', key) ?? key;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(bookingSessionProvider);
    final code = session.lastBookingCode ?? _t(context, 'stepSuccess.appointmentTimeMissing');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 108,
                height: 108,
                decoration: const BoxDecoration(
                  color: AppColors.brandSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 72,
                  color: AppColors.brand,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _t(context, 'stepSuccess.title'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_t(context, 'stepSuccess.bookingCodeLabel')}: $code',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (session.branch != null) ...[
                const SizedBox(height: 8),
                Text(session.branch!.displayName, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.navy.withValues(alpha: 0.06),
                  ),
                ),
                child: Column(
                  children: [
                    Semantics(
                      label: _t(context, 'stepSuccess.checkInQrAria'),
                      child: QrImageView(
                        data: buildBookingQrUrl(code),
                        version: QrVersions.auto,
                        size: 180,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _t(context, 'qrCheckIn.title'),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      buildBookingQrUrl(code),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.navy.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => context.go('/booking/qr/$code'),
                  child: Text(_t(context, 'qrDetail.pageTitle')),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.line),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    ref.read(bookingSessionProvider.notifier).clear();
                    context.go('/');
                  },
                  child: Text(_t(context, 'qrCheckIn.backHome')),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => context.go('/appointments'),
                  child: Text(_t(context, 'stepSuccess.manageAppointments')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
