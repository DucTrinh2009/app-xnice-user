import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/i18n/app_localizations.dart';
import '../models/onice_book_models.dart';
import '../providers/booking_dependencies.dart';
import '../providers/booking_session_provider.dart';
import 'booking_detail_view.dart';

class BookingQrScreen extends ConsumerStatefulWidget {
  const BookingQrScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<BookingQrScreen> createState() => _BookingQrScreenState();
}

class _BookingQrScreenState extends ConsumerState<BookingQrScreen> {
  final _contact = TextEditingController();
  BookingInfoForUser? _booking;
  bool _verified = false;
  bool _loading = false;
  String? _error;
  bool _dialogShown = false;

  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('booking', key) ?? key;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showAccessDialog());
  }

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final contact = _contact.text.trim();
    if (contact.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = await ref.read(bookingApiServiceProvider.future);
      final booking = await api.getBookingInfoForUser(
        code: widget.code,
        contact: contact,
      );
      if (mounted) {
        setState(() {
          _booking = booking;
          _verified = true;
          _loading = false;
        });
        Navigator.of(context).pop();
      }
    } on ApiException catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _t('qrDetail.accessDialog.contactMismatch');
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

  Future<void> _showAccessDialog() async {
    if (_dialogShown || _verified) return;
    _dialogShown = true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            title: Text(_t('qrDetail.accessDialog.title')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_t('qrDetail.accessDialog.description')),
                  const SizedBox(height: 12),
                  Text('Mã: ${widget.code}'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _contact,
                    decoration: InputDecoration(
                      labelText: _t('qrDetail.accessDialog.inputLabel'),
                      hintText: _t('qrDetail.accessDialog.inputPlaceholder'),
                      prefixIcon: const Icon(Icons.verified_user_outlined),
                    ),
                    onSubmitted: (_) => _verify(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: _loading ? null : () => context.pop(),
                child: Text(_t('qrDetail.accessDialog.cancel')),
              ),
              FilledButton(
                onPressed: _loading ? null : _verify,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_t('qrDetail.accessDialog.confirm')),
              ),
            ],
          ),
        );
      },
    );
    if (mounted && !_verified) context.pop();
  }

  Future<void> _cancel() async {
    final booking = _booking;
    if (booking == null || !booking.canCancel) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('qrDetail.cancelDialog.title')),
        content: Text(_t('qrDetail.cancelDialog.content')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_t('qrDetail.cancelDialog.no')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_t('qrDetail.cancelDialog.confirm')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    var token = ref.read(bookingSessionProvider).anonymousAccessToken;
    try {
      final api = await ref.read(bookingApiServiceProvider.future);
      if (token == null) {
        final anon = await api.createAnonymousToken();
        token = anon.accessToken;
      }
      await api.cancelBooking(bearerToken: token, bookingId: booking.bookingId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('qrDetail.cancelSuccess'))),
        );
        setState(() => _verified = false);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('qrDetail.cancelError'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_verified && _booking != null) {
      return Scaffold(
        appBar: AppBar(title: Text('Lịch ${widget.code}')),
        body: BookingDetailView(
          booking: _booking!,
          onCancel: _booking!.canCancel ? _cancel : null,
          onRebook: () => context.go('/'),
        ),
      );
    }

    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
