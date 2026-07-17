import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_notifier.dart';
import '../models/onice_book_models.dart';
import '../providers/booking_dependencies.dart';
import '../providers/booking_session_provider.dart';
import '../widgets/booking_step_scaffold.dart';

const _lookupDebounceMs = 500;
const _xniceCyan = Color(0xFF00B8D9);
const _xniceCyanSoft = Color(0xFFE6F9FC);

bool _isValidEmail(String email) {
  return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email.trim());
}

class BookingInfoStepScreen extends ConsumerStatefulWidget {
  const BookingInfoStepScreen({super.key});

  @override
  ConsumerState<BookingInfoStepScreen> createState() =>
      _BookingInfoStepScreenState();
}

class _BookingInfoStepScreenState extends ConsumerState<BookingInfoStepScreen> {
  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('booking', key) ?? key;
  }

  final _lastName = TextEditingController();
  final _firstName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _note = TextEditingController();
  bool _submitting = false;
  String? _error;
  String? _lookupCustomerId;
  bool _lockLastName = false;
  bool _lockFirstName = false;
  bool _lockPhone = false;
  bool _lockEmail = false;
  Timer? _emailDebounce;
  int _lookupGeneration = 0;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authProvider).session;
    if (auth != null) {
      final name = auth.user.userName;
      _firstName.text = name;
      if (auth.user.profileId != null) {
        _prefillProfile(auth.user.profileId!);
      }
    }
    _email.addListener(_onEmailChanged);
  }

  Future<void> _prefillProfile(String customerId) async {
    try {
      final api = await ref.read(customerApiServiceProvider.future);
      final profile = await api.getProfile();
      if (!mounted) return;
      setState(() {
        _lastName.text = profile.lastName ?? '';
        _firstName.text = profile.firstName ?? _firstName.text;
        _phone.text = profile.phone ?? '';
        _email.text = profile.email ?? '';
        _lookupCustomerId = customerId;
        _lockLastName = (profile.lastName ?? '').isNotEmpty;
        _lockFirstName = (profile.firstName ?? _firstName.text).isNotEmpty;
        _lockPhone = (profile.phone ?? '').isNotEmpty;
        _lockEmail = (profile.email ?? '').isNotEmpty;
      });
    } catch (_) {}
  }

  void _onEmailChanged() {
    _emailDebounce?.cancel();
    final email = _email.text.trim();
    if (!_isValidEmail(email)) {
      setState(() {
        _lookupCustomerId = null;
        if (!_lockFromAccount()) {
          _lockLastName = false;
          _lockFirstName = false;
          _lockPhone = false;
        }
      });
      return;
    }
    final generation = ++_lookupGeneration;
    _emailDebounce = Timer(const Duration(milliseconds: _lookupDebounceMs), () {
      unawaited(_lookupEmail(email, generation));
    });
  }

  bool _lockFromAccount() {
    return ref.read(authProvider).session?.user.profileId != null;
  }

  Future<String?> _resolveBearerToken() async {
    final authToken = ref.read(authProvider).session?.accessToken;
    if (authToken != null) return authToken;

    final session = ref.read(bookingSessionProvider);
    if (session.anonymousAccessToken != null) {
      return session.anonymousAccessToken;
    }

    final bookingApi = await ref.read(bookingApiServiceProvider.future);
    final deviceStorage = await ref.read(deviceIdStorageProvider.future);
    final deviceId = await deviceStorage.getOrCreateDeviceId();
    final anon = await bookingApi.createAnonymousToken(deviceId: deviceId);
    ref
        .read(bookingSessionProvider.notifier)
        .setAnonymousToken(anon.accessToken);
    return anon.accessToken;
  }

  Future<void> _lookupEmail(String email, int generation) async {
    try {
      final token = await _resolveBearerToken();
      if (token == null || generation != _lookupGeneration) return;

      final api = await ref.read(customerApiServiceProvider.future);
      final result = await api.lookupByEmail(email, bearerToken: token);
      if (!mounted || generation != _lookupGeneration) return;

      if (!result.found || result.customerId == null) {
        setState(() {
          _lookupCustomerId = null;
          if (!_lockFromAccount()) {
            _lockLastName = false;
            _lockFirstName = false;
            _lockPhone = false;
          }
        });
        return;
      }

      setState(() {
        _lookupCustomerId = result.customerId;
        if ((result.lastName ?? '').isNotEmpty && !_lockFromAccount()) {
          _lastName.text = result.lastName!;
          _lockLastName = true;
        }
        if ((result.firstName ?? '').isNotEmpty && !_lockFromAccount()) {
          _firstName.text = result.firstName!;
          _lockFirstName = true;
        }
        if ((result.phone ?? '').isNotEmpty && !_lockFromAccount()) {
          _phone.text = result.phone!;
          _lockPhone = true;
        }
      });
    } catch (_) {
      // Swallow — lookup must not block UX.
    }
  }

  @override
  void dispose() {
    _emailDebounce?.cancel();
    _email.removeListener(_onEmailChanged);
    _lastName.dispose();
    _firstName.dispose();
    _phone.dispose();
    _email.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final session = ref.read(bookingSessionProvider);
    final branch = session.branch;
    final time = session.timeBook;
    if (branch == null || time == null || session.services.isEmpty) return;

    final lastName = _lastName.text.trim();
    final firstName = _firstName.text.trim();
    final phone = _phone.text.trim();
    final email = _email.text.trim();
    if (lastName.isEmpty && firstName.isEmpty) {
      setState(() => _error = _t('stepInformation.errorName'));
      return;
    }
    if (phone.isEmpty) {
      setState(() => _error = _t('stepInformation.errorPhone'));
      return;
    }
    if (email.isEmpty) {
      setState(() => _error = _t('stepInformation.errorEmail'));
      return;
    }
    if (!_isValidEmail(email)) {
      setState(() => _error = _t('stepInformation.errorEmail'));
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final bookingApi = await ref.read(bookingApiServiceProvider.future);
      var token = session.anonymousAccessToken;
      token ??= await _resolveBearerToken();

      final auth = ref.read(authProvider).session;
      final customer = OniceBookCustomer(
        customerId: auth?.user.profileId ?? _lookupCustomerId,
        lastName: lastName.isEmpty ? null : lastName,
        firstName: firstName.isEmpty ? null : firstName,
        phone: phone,
        email: email,
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      );
      ref.read(bookingSessionProvider.notifier).setCustomer(customer);

      final staffId =
          session.staff?.isUnassigned == true ? null : session.staff?.id;
      final result = await bookingApi.submitWebBooking(
        bearerToken: token!,
        branchId: branch.id,
        scheduledDate: time.date,
        startTimeLocal: time.hour,
        serviceIds: session.services.map((s) => s.id).toList(),
        staffId: staffId,
        customer: customer,
        note: customer.note,
      );

      ref
          .read(bookingSessionProvider.notifier)
          .setLastBooking(id: result.bookingId, code: result.code);

      if (mounted) context.go('/booking/success');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error =
              '${_t('stepInformation.errorBookingFailed')} (${e.errorCode ?? e.statusCode})';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = _t('stepInformation.errorBookingFailed');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(bookingSessionProvider);
    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    return BookingStepScaffold(
      title: _t('stepInformation.title'),
      step: 4,
      totalSteps: 4,
      nextLabel: _t('stepInformation.nextLabel'),
      isLoading: _submitting,
      onNext: _submit,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (session.branch != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _xniceCyanSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _xniceCyan.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.branch!.displayName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (session.timeBook != null)
                    Text(
                      '${session.timeBook!.date} · ${session.timeBook!.hour}',
                    ),
                  const SizedBox(height: 8),
                  ...session.services.map(
                    (s) => Text('• ${s.name} - ${currency.format(s.price)}'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_t('shell.totalLabelBase')}: ${currency.format(session.totalPrice)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _lastName,
            readOnly: _lockLastName,
            decoration: InputDecoration(
              labelText: _t('stepInformation.lastNameLabel'),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _firstName,
            readOnly: _lockFirstName,
            decoration: InputDecoration(
              labelText: '${_t('stepInformation.firstNameLabel')} *',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            readOnly: _lockPhone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: '${_t('stepInformation.phoneLabel')} *',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            readOnly: _lockEmail,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: '${_t('stepInformation.emailLabel')} *',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: _t('stepInformation.noteLabel'),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ],
      ),
    );
  }
}
