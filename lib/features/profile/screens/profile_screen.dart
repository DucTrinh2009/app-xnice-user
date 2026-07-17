import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../booking/models/onice_book_models.dart';
import '../../booking/providers/booking_dependencies.dart';
import 'profile_account_tab.dart';
import '../widgets/profile_overview_tab.dart';

const _xniceCyan = Color(0xFF00B8D9);
const _xniceCyanSoft = Color(0xFFE6F9FC);

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.initialTab = 0});

  /// 0 = Hoạt động, 1 = Lịch sử đặt, 2 = Tài khoản
  final int initialTab;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  CustomerProfile? _profile;

  String _t(String key, [Map<String, Object>? params]) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('common', 'profilePage.$key', params) ?? key;
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final api = await ref.read(customerApiServiceProvider.future);
      final profile = await api.getProfile();
      if (mounted) setState(() => _profile = profile);
    } catch (_) {}
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(_t('logout')),
            content: Text(_t('logout')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(_t('logout')),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).logout();
      if (mounted) context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).session?.user;
    final displayName = _profile?.displayName ?? user?.userName ?? 'Khách';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _xniceCyanSoft,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: _xniceCyan,
                  foregroundColor: Colors.white,
                  child: Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'xNice',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      Text(
                        displayName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (_profile?.code != null)
                        Text(
                          _profile!.code,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: _t('logout'),
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: DefaultTabController(
            length: 3,
            initialIndex: widget.initialTab,
            child: Column(
              children: [
                TabBar(
                  labelColor: _xniceCyan,
                  indicatorColor: _xniceCyan,
                  tabs: [
                    Tab(text: _t('tabs.overview')),
                    Tab(text: _t('tabs.bookingHistory')),
                    Tab(text: _t('tabs.account')),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      ProfileOverviewTab(customerId: _profile?.id),
                      _BookingListTab(
                        scope: 'history',
                        customerId: _profile?.id,
                      ),
                      ProfileAccountTab(
                        profile: _profile,
                        onUpdated: _loadProfile,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BookingListTab extends ConsumerStatefulWidget {
  const _BookingListTab({required this.scope, this.customerId});

  final String scope;
  final String? customerId;

  @override
  ConsumerState<_BookingListTab> createState() => _BookingListTabState();
}

class _BookingListTabState extends ConsumerState<_BookingListTab> {
  List<CustomerBookingListItem> _items = [];
  bool _loading = true;

  String _t(String key, [Map<String, Object>? params]) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('common', 'profilePage.bookingHistory.$key', params) ?? key;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final customerId =
        widget.customerId ?? ref.read(authProvider).session?.user.profileId;
    if (customerId == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final api = await ref.read(customerApiServiceProvider.future);
      final items = await api.listBookings(
        customerId: customerId,
        scope: widget.scope,
      );
      if (mounted) {
        setState(() {
          _items = items;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return Center(child: Text(_t('empty')));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _xniceCyan.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => context.push('/booking/detail/${item.bookingId}'),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.branchDisplayName,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _xniceCyanSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.code,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _xniceCyan,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _MetaChip(
                        label: _t('fieldArrivalAt'),
                        value: '${item.scheduledDate} · ${item.startTimeLocal}',
                      ),
                      _MetaChip(
                        label: 'Trạng thái',
                        value: item.statusName,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text.rich(
        TextSpan(
          style: Theme.of(context).textTheme.bodySmall,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
