import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../discovery/providers/discovery_providers.dart';
import '../models/branch_list_filters.dart';

class ShopFilterSheet extends ConsumerStatefulWidget {
  const ShopFilterSheet({
    super.key,
    required this.initial,
    required this.onApply,
  });

  final BranchListFilters initial;
  final ValueChanged<BranchListFilters> onApply;

  @override
  ConsumerState<ShopFilterSheet> createState() => _ShopFilterSheetState();
}

class _ShopFilterSheetState extends ConsumerState<ShopFilterSheet> {
  late String? _provinceId;
  late String? _partnerType;
  late String _sortBy;

  @override
  void initState() {
    super.initState();
    _provinceId = widget.initial.provinceId;
    _partnerType = widget.initial.partnerType;
    _sortBy = widget.initial.sortBy;
  }

  @override
  Widget build(BuildContext context) {
    final provincesAsync = ref.watch(provinceListProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Bộ lọc tiệm',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              provincesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Lỗi tải tỉnh: $e'),
                data:
                    (provinces) => DropdownButtonFormField<String?>(
                      initialValue: _provinceId,
                      decoration: const InputDecoration(
                        labelText: 'Tỉnh/thành',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Toàn quốc'),
                        ),
                        ...provinces.map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _provinceId = v),
                    ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _partnerType,
                decoration: const InputDecoration(labelText: 'Loại hình'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Tất cả')),
                  DropdownMenuItem(value: 'individual', child: Text('Cá nhân')),
                  DropdownMenuItem(
                    value: 'business',
                    child: Text('Doanh nghiệp'),
                  ),
                ],
                onChanged: (v) => setState(() => _partnerType = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _sortBy,
                decoration: const InputDecoration(labelText: 'Sắp xếp'),
                items: const [
                  DropdownMenuItem(
                    value: 'views',
                    child: Text('Nhiều lượt xem'),
                  ),
                  DropdownMenuItem(
                    value: 'likes',
                    child: Text('Nhiều yêu thích'),
                  ),
                  DropdownMenuItem(
                    value: 'bookings',
                    child: Text('Nhiều đặt lịch'),
                  ),
                ],
                onChanged: (v) => setState(() => _sortBy = v ?? 'views'),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  widget.onApply(
                    BranchListFilters(
                      provinceId: _provinceId,
                      partnerType: _partnerType,
                      sortBy: _sortBy,
                    ),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Áp dụng'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showShopFilterSheet(
  BuildContext context, {
  required BranchListFilters initial,
  required ValueChanged<BranchListFilters> onApply,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => ShopFilterSheet(initial: initial, onApply: onApply),
  );
}
