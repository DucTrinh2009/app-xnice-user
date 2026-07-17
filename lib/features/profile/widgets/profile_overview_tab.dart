import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../booking/models/onice_book_models.dart';
import '../../booking/providers/booking_dependencies.dart';
import 'profile_recent_interactions_section.dart';

const _pendingStatuses = {'pending_confirmation', 'confirmed'};
const _xniceCyanSoft = Color(0xFFE6F9FC);

class ProfileOverviewTab extends ConsumerStatefulWidget {
  const ProfileOverviewTab({super.key, this.customerId});

  final String? customerId;

  @override
  ConsumerState<ProfileOverviewTab> createState() => _ProfileOverviewTabState();
}

class _ProfileOverviewTabState extends ConsumerState<ProfileOverviewTab> {
  List<CustomerBookingListItem> _items = [];
  bool _loading = true;

  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('common', 'profilePage.overview.pendingBookings.$key') ??
        key;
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
        scope: 'activity',
      );
      if (mounted) {
        setState(() {
          _items =
              items.where((b) => _pendingStatuses.contains(b.status)).toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(authProvider).session != null;

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            _t('title'),
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_items.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(_t('empty')),
          )
        else
          ..._items.map(
            (item) => Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              decoration: BoxDecoration(
                color: _xniceCyanSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                title: Text(item.branchDisplayName),
                subtitle: Text(
                  '${item.scheduledDate} ${item.startTimeLocal} · ${item.statusName}',
                ),
                trailing: Text(item.code, style: const TextStyle(fontSize: 12)),
                onTap: () => context.push('/booking/detail/${item.bookingId}'),
              ),
            ),
          ),
        ProfileRecentInteractionsSection(enabled: enabled),
      ],
    );
  }
}
