import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/providers/locale_provider.dart';
import '../../booking/providers/booking_dependencies.dart';

class ProviderRegisterScreen extends ConsumerStatefulWidget {
  const ProviderRegisterScreen({super.key});

  @override
  ConsumerState<ProviderRegisterScreen> createState() =>
      _ProviderRegisterScreenState();
}

class _ProviderRegisterScreenState extends ConsumerState<ProviderRegisterScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _providerName = TextEditingController();
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  String _partnerType = 'individual';
  String? _otpId;
  bool _otpSent = false;
  bool _loading = false;
  String? _error;
  String? _success;

  static const _partnerTypes = ['individual', 'business'];

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _providerName.dispose();
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    if (key.startsWith('shop.')) {
      return l10n?.t('shop', key.substring(5)) ?? key;
    }
    return l10n?.t('home', key) ?? key;
  }

  String _partnerTypeLabel(String type) {
    if (type == 'individual') {
      return _t('shop.listPartnerTypeIndividual');
    }
    return _t('shop.listPartnerTypeBusiness');
  }

  Future<String> _anonymousToken() async {
    final bookingApi = await ref.read(bookingApiServiceProvider.future);
    final deviceStorage = await ref.read(deviceIdStorageProvider.future);
    final deviceId = await deviceStorage.getOrCreateDeviceId();
    final result = await bookingApi.createAnonymousToken(deviceId: deviceId);
    return result.accessToken;
  }

  Future<void> _sendOtp() async {
    final email = _email.text.trim();
    if (email.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final customerApi = await ref.read(customerApiServiceProvider.future);
      final exists = await customerApi.accountCheckExists(email);
      if (exists) {
        setState(() {
          _loading = false;
          _error = 'Email đã được sử dụng';
        });
        return;
      }
      final token = await _anonymousToken();
      final otp = await customerApi.sendProviderOtp(
        bearerToken: token,
        email: email,
      );
      setState(() {
        _otpId = otp.otpId;
        _otpSent = true;
        _loading = false;
      });
    } on ApiException catch (e) {
      setState(() {
        _loading = false;
        _error = e.errorCode ?? 'Gửi OTP thất bại';
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = 'Gửi OTP thất bại';
      });
    }
  }

  Future<void> _submit() async {
    final otpId = _otpId;
    if (otpId == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final token = await _anonymousToken();
      final api = await ref.read(customerApiServiceProvider.future);
      await api.registerProvider(
        bearerToken: token,
        email: _email.text.trim(),
        password: _password.text,
        displayName: _providerName.text.trim(),
        partnerType: _partnerType,
        otpId: otpId,
        otpCode: _otp.text.trim(),
        phoneNumber: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      );
      setState(() {
        _loading = false;
        _success = 'Đăng ký thành công. Vui lòng đăng nhập app NCC.';
      });
    } on ApiException catch (e) {
      setState(() {
        _loading = false;
        _error = e.errorCode ?? 'Đăng ký thất bại';
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = 'Đăng ký thất bại';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng ký đối tác')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _providerName,
            decoration: const InputDecoration(labelText: 'Tên tiệm / NCC'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'SĐT (tuỳ chọn)'),
          ),
          const SizedBox(height: 12),
          Text(
            _t('businessPromo.registerDialog.partnerTypeTitle'),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _partnerTypes.map((type) {
              final selected = _partnerType == type;
              return ChoiceChip(
                label: Text(_partnerTypeLabel(type)),
                selected: selected,
                onSelected: (_) => setState(() => _partnerType = type),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mật khẩu'),
          ),
          if (_otpSent) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _otp,
              decoration: const InputDecoration(labelText: 'Mã OTP'),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          if (_success != null) ...[
            const SizedBox(height: 12),
            Text(_success!, style: const TextStyle(color: Colors.green)),
          ],
          const SizedBox(height: 24),
          if (!_otpSent)
            FilledButton(
              onPressed: _loading ? null : _sendOtp,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Gửi OTP'),
            )
          else
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Hoàn tất đăng ký'),
            ),
        ],
      ),
    );
  }
}
