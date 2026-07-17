import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/providers/locale_provider.dart';
import '../../booking/models/onice_book_models.dart';
import '../../booking/providers/booking_dependencies.dart';

const _xniceCyan = Color(0xFF00B8D9);

class ProfileAccountTab extends ConsumerStatefulWidget {
  const ProfileAccountTab({super.key, this.profile, required this.onUpdated});

  final CustomerProfile? profile;
  final VoidCallback onUpdated;

  @override
  ConsumerState<ProfileAccountTab> createState() => _ProfileAccountTabState();
}

class _ProfileAccountTabState extends ConsumerState<ProfileAccountTab> {
  late final _firstName = TextEditingController(
    text: widget.profile?.firstName,
  );
  late final _lastName = TextEditingController(text: widget.profile?.lastName);
  late final _phone = TextEditingController(text: widget.profile?.phone);
  late final _email = TextEditingController(text: widget.profile?.email);
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _saving = false;
  bool _savingPassword = false;
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;
  String? _passwordError;
  String? _passwordSuccess;

  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('common', 'profilePage.account.$key') ?? key;
  }

  @override
  void didUpdateWidget(covariant ProfileAccountTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile != oldWidget.profile && widget.profile != null) {
      _firstName.text = widget.profile!.firstName ?? '';
      _lastName.text = widget.profile!.lastName ?? '';
      _phone.text = widget.profile!.phone ?? '';
      _email.text = widget.profile!.email ?? '';
    }
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final api = await ref.read(customerApiServiceProvider.future);
      await api.updateProfile(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
      );
      widget.onUpdated();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('info.savedMessage'))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('info.errorSaveFailed'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _savePassword() async {
    final isPasswordSet = widget.profile?.isPasswordSet ?? false;
    setState(() {
      _passwordError = null;
      _passwordSuccess = null;
    });

    if (isPasswordSet && _currentPassword.text.trim().isEmpty) {
      setState(() => _passwordError = _t('password.errorCurrentRequired'));
      return;
    }
    if (_newPassword.text.trim().isEmpty) {
      setState(() => _passwordError = _t('password.errorNewRequired'));
      return;
    }
    if (_newPassword.text != _confirmPassword.text) {
      setState(() => _passwordError = _t('password.errorConfirmMismatch'));
      return;
    }

    setState(() => _savingPassword = true);
    try {
      final api = await ref.read(customerApiServiceProvider.future);
      await api.updatePassword(
        currentPassword:
            isPasswordSet ? _currentPassword.text.trim() : null,
        newPassword: _newPassword.text,
        confirmPassword: _confirmPassword.text,
      );
      _currentPassword.clear();
      _newPassword.clear();
      _confirmPassword.clear();
      widget.onUpdated();
      if (mounted) {
        setState(() {
          _passwordSuccess =
              isPasswordSet
                  ? _t('password.savedMessage')
                  : _t('password.createdMessage');
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _passwordError =
              ((e.errors != null && e.errors!.isNotEmpty)
                  ? e.errors!.first.message
                  : null) ??
              e.message ??
              _t('password.errorSaveFailed');
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _passwordError = _t('password.errorSaveFailed'));
      }
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool visible,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: !visible,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
          tooltip: visible ? _t('password.hidePassword') : _t('password.showPassword'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPasswordSet = widget.profile?.isPasswordSet ?? false;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('subTabs.info'),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _lastName,
                decoration: InputDecoration(labelText: _t('info.lastName')),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _firstName,
                decoration: InputDecoration(labelText: _t('info.firstName')),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                decoration: InputDecoration(labelText: _t('info.phone')),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _email,
                decoration: InputDecoration(labelText: _t('info.loginEmail')),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _xniceCyan,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _saving ? null : _save,
                  child:
                      _saving
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Text(_t('info.save')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('subTabs.password'),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              if (isPasswordSet) ...[
                _passwordField(
                  controller: _currentPassword,
                  label: _t('password.currentPassword'),
                  visible: _showCurrentPassword,
                  onToggle:
                      () => setState(
                        () => _showCurrentPassword = !_showCurrentPassword,
                      ),
                ),
                const SizedBox(height: 12),
              ],
              _passwordField(
                controller: _newPassword,
                label: _t('password.newPassword'),
                visible: _showNewPassword,
                onToggle:
                    () => setState(() => _showNewPassword = !_showNewPassword),
              ),
              const SizedBox(height: 12),
              _passwordField(
                controller: _confirmPassword,
                label: _t('password.confirmPassword'),
                visible: _showConfirmPassword,
                onToggle:
                    () => setState(
                      () => _showConfirmPassword = !_showConfirmPassword,
                    ),
              ),
              if (_passwordError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _passwordError!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              if (_passwordSuccess != null) ...[
                const SizedBox(height: 12),
                Text(
                  _passwordSuccess!,
                  style: const TextStyle(color: Color(0xFF1F7A45)),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _xniceCyan,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _savingPassword ? null : _savePassword,
                  child:
                      _savingPassword
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Text(
                            isPasswordSet
                                ? _t('password.save')
                                : _t('password.createPassword'),
                          ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.language, color: _xniceCyan),
          title: Text(AppLocalizations.maybeOf(context)?.t('common', 'locale.pickerAria') ?? 'Ngôn ngữ'),
          subtitle: Text(
            ref
                .watch(localeProvider)
                .maybeWhen(
                  data:
                      (l) =>
                          l.languageCode == 'vi'
                              ? (AppLocalizations.maybeOf(context)?.t('common', 'locale.optionVi') ?? 'Tiếng Việt')
                              : (AppLocalizations.maybeOf(context)?.t('common', 'locale.optionEn') ?? 'English'),
                  orElse: () => '...',
                ),
          ),
          onTap: () async {
            final current =
                ref.read(localeProvider).valueOrNull?.languageCode ?? 'vi';
            final next = current == 'vi' ? 'en' : 'vi';
            await switchLocale(ref, next);
          },
        ),
        ListTile(
          leading: const Icon(Icons.article_outlined, color: _xniceCyan),
          title: Text(AppLocalizations.maybeOf(context)?.t('common', 'header.blog') ?? 'Blog xNice'),
          onTap: () => context.push('/blog'),
        ),
        ListTile(
          leading: const Icon(Icons.storefront_outlined, color: _xniceCyan),
          title: const Text('Đăng ký làm đối tác'),
          onTap: () => context.push('/provider-register'),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined, color: _xniceCyan),
          title: const Text('Chính sách bảo mật'),
          onTap: () => context.push('/privacy-policy'),
        ),
        ListTile(
          leading: const Icon(Icons.description_outlined, color: _xniceCyan),
          title: const Text('Điều khoản dịch vụ'),
          onTap: () => context.push('/terms-service'),
        ),
      ],
    );
  }
}
