import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../discovery/providers/discovery_providers.dart';
import '../../location/models/province_models.dart';

class ProvinceSelectorSheet extends ConsumerStatefulWidget {
  const ProvinceSelectorSheet({super.key});

  @override
  ConsumerState<ProvinceSelectorSheet> createState() =>
      _ProvinceSelectorSheetState();
}

class _ProvinceSelectorSheetState extends ConsumerState<ProvinceSelectorSheet> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final provincesAsync = ref.watch(provinceListProvider);
    final selected = ref.watch(selectedProvinceProvider).valueOrNull;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (context, scrollController) {
        return Material(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Tìm tỉnh/thành',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _filter = v.trim().toLowerCase()),
                ),
              ),
              if (selected != null)
                ListTile(
                  leading: const Icon(Icons.clear),
                  title: const Text('Bỏ lọc địa điểm'),
                  onTap: () async {
                    await ref.read(selectedProvinceProvider.notifier).clear();
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              Expanded(
                child: provincesAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Lỗi: $e')),
                  data: (provinces) {
                    final filtered = provinces
                        .where((p) =>
                            _filter.isEmpty ||
                            p.name.toLowerCase().contains(_filter))
                        .toList();
                    return ListView.builder(
                      controller: scrollController,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final province = filtered[index];
                        final isSelected = province.id == selected?.id;
                        return ListTile(
                          title: Text(province.name),
                          trailing: isSelected
                              ? const Icon(Icons.check, color: Colors.green)
                              : null,
                          onTap: () => _select(province),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _select(ProvinceListItem province) async {
    await ref.read(selectedProvinceProvider.notifier).select(province);
    if (mounted) Navigator.pop(context);
  }
}

void showProvinceSelector(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const ProvinceSelectorSheet(),
  );
}

class ProvinceChip extends ConsumerWidget {
  const ProvinceChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provinceAsync = ref.watch(selectedProvinceProvider);
    final label = provinceAsync.maybeWhen(
      data: (p) => p?.name ?? 'Toàn quốc',
      orElse: () => 'Toàn quốc',
    );

    return ActionChip(
      avatar: const Icon(Icons.location_on_outlined, size: 18),
      label: Text(label),
      onPressed: () => showProvinceSelector(context),
    );
  }
}
