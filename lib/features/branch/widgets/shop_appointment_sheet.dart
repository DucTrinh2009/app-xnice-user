import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../booking/models/onice_book_models.dart';
import '../../booking/providers/booking_session_provider.dart';
import '../models/branch_detail_models.dart';
import '../models/branch_service_list_models.dart';

class ShopAppointmentSheet extends ConsumerStatefulWidget {
  const ShopAppointmentSheet({
    super.key,
    required this.branch,
    required this.groups,
    this.appendOnly = false,
  });

  final BranchDetail branch;
  final List<BranchServiceGroup> groups;
  final bool appendOnly;

  @override
  ConsumerState<ShopAppointmentSheet> createState() =>
      _ShopAppointmentSheetState();
}

class _ShopAppointmentSheetState extends ConsumerState<ShopAppointmentSheet> {
  final _selected = <String>{};
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BranchServiceGroup> get _filteredGroups {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.groups;
    return widget.groups
        .map((group) {
          final items =
              group.items
                  .where((s) => s.name.toLowerCase().contains(q))
                  .toList();
          if (items.isEmpty) return null;
          return BranchServiceGroup(
            groupId: group.groupId,
            groupName: group.groupName,
            items: items,
          );
        })
        .whereType<BranchServiceGroup>()
        .toList();
  }

  int get _totalPrice {
    var total = 0;
    for (final group in widget.groups) {
      for (final item in group.items) {
        if (_selected.contains(item.id)) total += item.basePrice;
      }
    }
    return total;
  }

  void _toggle(String serviceId, bool? value) {
    setState(() {
      if (value == true) {
        _selected.add(serviceId);
      } else {
        _selected.remove(serviceId);
      }
    });
  }

  void _startBooking() {
    if (_selected.isEmpty) return;
    final lines = <OniceBookServiceLine>[];
    for (final group in widget.groups) {
      for (final item in group.items) {
        if (_selected.contains(item.id)) {
          lines.add(
            OniceBookServiceLine(
              id: item.id,
              name: item.name,
              price: item.basePrice,
              currency: item.currency,
              durationMinutes: item.durationMinutes,
              groupName: group.groupName,
            ),
          );
        }
      }
    }
    final branchRef = OniceBookBranch(
      id: widget.branch.id,
      slug: widget.branch.slug,
      code: widget.branch.code,
      displayName: widget.branch.name,
      address: widget.branch.address,
      timeZone: widget.branch.timeZone,
    );
    final notifier = ref.read(bookingSessionProvider.notifier);
    if (widget.appendOnly) {
      notifier.appendServices(branch: branchRef, newLines: lines);
    } else {
      notifier
        ..setBranch(branchRef)
        ..setServices(lines);
    }
    Navigator.pop(context);
    if (!widget.appendOnly) {
      context.go('/booking/service');
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.navy.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.branch.name,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (widget.branch.address != null)
                            Text(
                              widget.branch.address!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Tìm dịch vụ...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _filteredGroups.length,
                  itemBuilder: (context, index) {
                    final group = _filteredGroups[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                          child: Text(
                            group.groupName,
                            style: Theme.of(
                              context,
                            ).textTheme.titleSmall?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        ...group.items.map((item) {
                          final price = currency.format(item.basePrice);
                          final selected = _selected.contains(item.id);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.brandSoft : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color:
                                    selected
                                        ? AppColors.brand
                                        : AppColors.navy.withValues(
                                          alpha: 0.06,
                                        ),
                              ),
                            ),
                            child: CheckboxListTile(
                              value: selected,
                              activeColor: AppColors.brand,
                              onChanged:
                                  item.isOnlineBookable
                                      ? (v) => _toggle(item.id, v)
                                      : null,
                              title: Text(item.name),
                              subtitle: Text(
                                '$price · ${item.durationMinutes} phút',
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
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
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selected.isEmpty
                                ? 'Chọn ít nhất 1 dịch vụ'
                                : '${_selected.length} dịch vụ · ${currency.format(_totalPrice)}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _selected.isEmpty ? null : _startBooking,
                          child: const Text('Đặt lịch'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

void showShopAppointmentSheet(
  BuildContext context, {
  required BranchDetail branch,
  required List<BranchServiceGroup> groups,
  bool appendOnly = false,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder:
        (context) => ShopAppointmentSheet(
          branch: branch,
          groups: groups,
          appendOnly: appendOnly,
        ),
  );
}
