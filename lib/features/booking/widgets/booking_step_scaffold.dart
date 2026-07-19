import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/safe_screen_body.dart';
import '../providers/booking_session_provider.dart';

const _tealGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF84CFA6), Color(0xFF247F70), Color(0xFF1A6356)],
  stops: [0.0, 0.55, 1.0],
);

class BookingStepScaffold extends ConsumerWidget {
  const BookingStepScaffold({
    super.key,
    required this.title,
    required this.step,
    required this.totalSteps,
    required this.child,
    this.onNext,
    this.nextLabel,
    this.nextEnabled = true,
    this.isLoading = false,
  });

  final String title;
  final int step;
  final int totalSteps;
  final Widget child;
  final VoidCallback? onNext;
  final String? nextLabel;
  final bool nextEnabled;
  final bool isLoading;

  String _t(AppLocalizations? l10n, String key, [Map<String, Object>? params]) {
    return l10n?.t('booking', key, params) ?? key;
  }

  String _shopT(AppLocalizations? l10n, String key, [Map<String, Object>? params]) {
    return l10n?.t('shop', key, params) ?? key;
  }

  String _serviceCountSuffix(AppLocalizations? l10n, int count) {
    if (count <= 0) return '';
    final lang = l10n?.locale.languageCode ?? 'vi';
    if (lang == 'vi') {
      return ' ${_t(l10n, 'shell.totalServicesCountVi', {'count': count})}';
    }
    if (count == 1) {
      return ' ${_t(l10n, 'shell.totalServicesCountEnOne')}';
    }
    return ' ${_t(l10n, 'shell.totalServicesCountEnMany', {'count': count})}';
  }

  String? _formatTimeBook(AppLocalizations? l10n, String? date, String? hour) {
    if (date == null || hour == null) return null;
    return '$hour · $date';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(bookingSessionProvider);
    final l10n = AppLocalizations.maybeOf(context);
    final localeTag = l10n?.locale.languageCode == 'en' ? 'en_US' : 'vi_VN';
    final currency = NumberFormat.currency(locale: localeTag, symbol: '₫');
    final serviceCount = session.services.length;
    final totalPrice = session.totalPrice;
    final durationMinutes = session.totalDurationMinutes;
    final timeBookText = _formatTimeBook(
      l10n,
      session.timeBook?.date,
      session.timeBook?.hour,
    );
    final resolvedNextLabel =
        nextLabel ??
        (step >= totalSteps
            ? _t(l10n, 'shell.complete')
            : _t(l10n, 'shell.continue'));

    return SafeScreenBody(
      bottom: false,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0x1A2B333E)), // border-[#2B333E]/10
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.brandSoft,
                        foregroundColor: AppColors.navy,
                      ),
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: _tealGradient,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brand.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.brand.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        '$step/$totalSteps',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: step / totalSteps,
                backgroundColor: AppColors.navy.withValues(alpha: 0.08),
                color: AppColors.brand,
              ),
            ),
          ),
          Expanded(child: child),
          if (onNext != null)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  top: BorderSide(color: AppColors.line),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        label: _t(l10n, 'shell.footerAria'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.navy.withValues(
                                        alpha: 0.85,
                                      ),
                                      height: 1.45,
                                    ),
                                children: [
                                  TextSpan(
                                    text: _t(l10n, 'shell.totalLabelBase'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (serviceCount > 0)
                                    TextSpan(
                                      text: _serviceCountSuffix(
                                        l10n,
                                        serviceCount,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF5C6773),
                                      ),
                                    ),
                                  const TextSpan(text: ': '),
                                  TextSpan(
                                    text:
                                        serviceCount > 0
                                            ? currency.format(totalPrice)
                                            : '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text.rich(
                              TextSpan(
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.navy.withValues(
                                        alpha: 0.85,
                                      ),
                                      height: 1.45,
                                    ),
                                children: [
                                  TextSpan(
                                    text: _t(l10n, 'shell.durationLabel'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const TextSpan(text: ' '),
                                  TextSpan(
                                    text:
                                        durationMinutes > 0
                                            ? _shopT(
                                              l10n,
                                              'services.durationMinutes',
                                              {'minutes': durationMinutes},
                                            )
                                            : '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text.rich(
                              TextSpan(
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.navy.withValues(
                                        alpha: 0.85,
                                      ),
                                      height: 1.45,
                                    ),
                                children: [
                                  TextSpan(
                                    text: _t(l10n, 'shell.timeBookLabel'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const TextSpan(text: ' '),
                                  TextSpan(
                                    text: timeBookText ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.accent.withValues(
                              alpha: 0.35,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed:
                              nextEnabled && !isLoading ? onNext : null,
                          child:
                              isLoading
                                  ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                  : Text(
                                    isLoading && step >= totalSteps
                                        ? _t(l10n, 'shell.completeSubmitting')
                                        : resolvedNextLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
