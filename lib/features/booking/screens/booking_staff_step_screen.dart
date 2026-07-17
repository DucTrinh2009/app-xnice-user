import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/media_url.dart';
import '../../branch/models/branch_staff_models.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../models/onice_book_models.dart';
import '../providers/booking_session_provider.dart';
import '../widgets/booking_step_scaffold.dart';

const _xniceCyan = Color(0xFF00B8D9);
const _xniceCyanSoft = Color(0xFFE6F9FC);

class BookingStaffStepScreen extends ConsumerStatefulWidget {
  const BookingStaffStepScreen({super.key});

  @override
  ConsumerState<BookingStaffStepScreen> createState() =>
      _BookingStaffStepScreenState();
}

class _BookingStaffStepScreenState
    extends ConsumerState<BookingStaffStepScreen> {
  List<BranchStaffItem> _staff = [];
  bool _loading = true;
  String? _selectedId = '__none__';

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
    final branchId = ref.read(bookingSessionProvider).branch?.id;
    if (branchId == null) return;
    try {
      final api = await ref.read(branchApiServiceProvider.future);
      final staff = await api.getBranchStaff(branchId);
      if (mounted) {
        setState(() {
          _staff = staff;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _continue() {
    OniceBookStaff? selected;
    if (_selectedId == '__none__') {
      selected = const OniceBookStaff.unassigned();
    } else if (_selectedId != null) {
      final item = _staff.firstWhere((s) => s.id == _selectedId);
      selected = OniceBookStaff(
        id: item.id,
        name: item.displayName,
        avatar: item.avatar,
        roleTitle: item.roleTitle,
      );
    }
    ref.read(bookingSessionProvider.notifier).setStaff(selected);
    context.go('/booking/calendar');
  }

  @override
  Widget build(BuildContext context) {
    return BookingStepScaffold(
      title: _t('stepStaff.sectionTitle'),
      step: 2,
      totalSteps: 4,
      nextEnabled: _selectedId != null,
      onNext: _continue,
      child:
          _loading
              ? Center(child: Text(_t('stepStaff.listLoading')))
              : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      _t('stepStaff.sectionDescription'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.navy.withValues(alpha: 0.72),
                      ),
                    ),
                  ),
                  _staffTile(
                    id: '__none__',
                    name: _t('stepStaff.anyStaffLabel'),
                    subtitle: _t('stepStaff.anyStaffSubtitle'),
                    avatarUrl: null,
                  ),
                  ..._staff.map(
                    (s) => _staffTile(
                      id: s.id,
                      name: s.displayName,
                      subtitle: s.roleTitle,
                      avatarUrl: resolveMediaUrl(s.avatar),
                    ),
                  ),
                ],
              ),
    );
  }

  Widget _staffTile({
    required String id,
    required String name,
    String? subtitle,
    String? avatarUrl,
  }) {
    final selected = _selectedId == id;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: selected ? _xniceCyanSoft : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? _xniceCyan : AppColors.navy.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: selected ? _xniceCyan : _xniceCyanSoft,
          foregroundColor: selected ? Colors.white : AppColors.navy,
          backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
          child: avatarUrl == null ? const Icon(Icons.person) : null,
        ),
        title: Text(name),
        subtitle:
            subtitle != null
                ? Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.7),
                  ),
                )
                : null,
        trailing:
            selected ? const Icon(Icons.check_circle, color: _xniceCyan) : null,
        onTap: () => setState(() => _selectedId = id),
      ),
    );
  }
}
