import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../booking/providers/booking_dependencies.dart';
import '../models/onice_book_models.dart';
import 'booking_detail_view.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  BookingInfoForUser? _booking;
  bool _loading = true;
  String? _error;

  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('booking', key) ?? key;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = await ref.read(customerApiServiceProvider.future);
      final booking =
          await api.getCustomerBookingInfo(bookingId: widget.bookingId);
      if (mounted) {
        setState(() {
          _booking = booking;
          _loading = false;
        });
      }
    } on ApiException catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _t('qrDetail.notFoundDescription');
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _t('qrDetail.accessDialog.loadError');
        });
      }
    }
  }

  Future<void> _cancel() async {
    final booking = _booking;
    if (booking == null || !booking.canCancel) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy lịch hẹn'),
        content: const Text('Bạn có chắc muốn hủy lịch hẹn này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hủy lịch'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final api = await ref.read(bookingApiServiceProvider.future);
      final token = ref.read(authProvider).session?.accessToken;
      if (token == null) return;
      await api.cancelBooking(bearerToken: token, bookingId: booking.bookingId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã hủy lịch hẹn')),
        );
        await _load();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không hủy được lịch hẹn')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _booking == null) {
      return Scaffold(
        appBar: AppBar(title: Text(_t('qrDetail.pageTitle'))),
        body: Center(child: Text(_error ?? _t('qrDetail.notFoundTitle'))),
      );
    }
    final booking = _booking!;
    return Scaffold(
      appBar: AppBar(title: Text('Lịch ${booking.code}')),
      body: BookingDetailView(
        booking: booking,
        onCancel: booking.canCancel ? _cancel : null,
        onRebook: () => context.go('/'),
      ),
    );
  }
}
