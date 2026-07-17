import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../discovery/providers/discovery_providers.dart';
import '../models/service_list_models.dart';

class ServiceFilterSheet extends ConsumerStatefulWidget {
  const ServiceFilterSheet({
    super.key,
    required this.initial,
    required this.onApply,
  });

  final ServiceListFilters initial;
  final ValueChanged<ServiceListFilters> onApply;

  @override
  ConsumerState<ServiceFilterSheet> createState() => _ServiceFilterSheetState();
}

class _ServiceFilterSheetState extends ConsumerState<ServiceFilterSheet> {
  late String? _provinceId;
  late String _sortBy;
  late int? _minPrice;
  late int? _maxPrice;

  static const _priceSteps = <int?>[null, 100000, 200000, 500000, 1000000];

  @override
  void initState() {
    super.initState();
    _provinceId = widget.initial.provinceId;
    _sortBy = widget.initial.sortBy;
    _minPrice = widget.initial.minPrice;
    _maxPrice = widget.initial.maxPrice;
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
                'Bộ lọc dịch vụ',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              provincesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Lỗi: $e'),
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
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                initialValue: _minPrice,
                decoration: const InputDecoration(labelText: 'Giá từ'),
                items:
                    _priceSteps
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(
                              v == null ? 'Không giới hạn' : '${v ~/ 1000}k',
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (v) => setState(() => _minPrice = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                initialValue: _maxPrice,
                decoration: const InputDecoration(labelText: 'Giá đến'),
                items:
                    _priceSteps
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(
                              v == null ? 'Không giới hạn' : '${v ~/ 1000}k',
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (v) => setState(() => _maxPrice = v),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  widget.onApply(
                    ServiceListFilters(
                      provinceId: _provinceId,
                      sortBy: _sortBy,
                      minPrice: _minPrice,
                      maxPrice: _maxPrice,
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

void showServiceFilterSheet(
  BuildContext context, {
  required ServiceListFilters initial,
  required ValueChanged<ServiceListFilters> onApply,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder:
        (context) => ServiceFilterSheet(initial: initial, onApply: onApply),
  );
}
