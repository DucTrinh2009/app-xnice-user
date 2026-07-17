import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xnice/xnice_loading_skeleton.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../../home/providers/home_providers.dart';
import '../models/service_group_models.dart';
import '../models/service_list_models.dart';
import '../widgets/service_card.dart';
import '../widgets/service_filter_sheet.dart';

const _primaryGreen = Color(0xFF16A34A);

class ServiceListScreen extends ConsumerStatefulWidget {
  const ServiceListScreen({super.key, this.initialGroupSlug});

  final String? initialGroupSlug;

  @override
  ConsumerState<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends ConsumerState<ServiceListScreen> {
  ServiceListFilters _filters = const ServiceListFilters();
  final _items = <ServiceListItem>[];
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int _page = 1;
  int _totalRecords = 0;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final province = ref.read(selectedProvinceProvider).valueOrNull;
    final groupSlug = widget.initialGroupSlug ?? ref.read(heroServiceGroupFilterProvider);
    if (province != null) {
      _filters = _filters.copyWith(provinceId: province.id);
    }
    if (groupSlug != null && groupSlug.isNotEmpty) {
      _filters = _filters.copyWith(serviceGroupSlug: groupSlug);
      ref.read(heroServiceGroupFilterProvider.notifier).state = null;
    }
    _searchController.addListener(() {
      setState(
        () => _searchQuery = _searchController.text.trim().toLowerCase(),
      );
    });
    _load(page: 1, reset: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ServiceListItem> get _visibleItems {
    if (_searchQuery.isEmpty) return _items;
    return _items.where((item) {
      final haystack =
          '${item.name} ${item.brandName} ${item.brandAddress ?? ''} ${item.serviceGroupName}'
              .toLowerCase();
      return haystack.contains(_searchQuery);
    }).toList();
  }

  Future<void> _load({required int page, required bool reset}) async {
    setState(() {
      if (reset) {
        _loading = true;
        _error = null;
      } else {
        _loadingMore = true;
      }
    });

    try {
      final api = await ref.read(serviceApiServiceProvider.future);
      final result = await api.listServices(
        provinceId: _filters.provinceId,
        minPrice: _filters.minPrice,
        maxPrice: _filters.maxPrice,
        serviceGroupSlug: _filters.serviceGroupSlug,
        sortBy: _filters.sortBy,
        page: page,
        pageSize: 12,
      );
      if (!mounted) return;
      setState(() {
        _page = result.pageIndex;
        _hasMore = result.hasMore;
        _totalRecords = result.totalRecords;
        if (reset) {
          _items
            ..clear()
            ..addAll(result.items);
        } else {
          final seen = _items.map((e) => e.mappingId).toSet();
          _items.addAll(result.items.where((e) => !seen.contains(e.mappingId)));
        }
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _applyFilters(ServiceListFilters filters) {
    setState(() => _filters = filters);
    if (filters.provinceId == null) {
      ref.read(selectedProvinceProvider.notifier).clear();
    } else {
      final provinces = ref.read(provinceListProvider).valueOrNull ?? [];
      for (final p in provinces) {
        if (p.id == filters.provinceId) {
          ref.read(selectedProvinceProvider.notifier).select(p);
          break;
        }
      }
    }
    _load(page: 1, reset: true);
  }

  void _selectGroup(ServiceGroupListItem? group) {
    if (!mounted) return;
    if (group == null) {
      context.go('/service');
      return;
    }
    context.go('/service/${group.slug}');
  }

  void _openCategoryDrawer(List<ServiceGroupListItem> groups) {
    final selectedSlug = _filters.serviceGroupSlug;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (sheetContext) => SafeArea(
            child: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Danh mục dịch vụ',
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text('Đóng'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _CategoryRowItem(
                      label: 'Tất cả',
                      icon: Icons.apps,
                      selected: selectedSlug == null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _selectGroup(null);
                      },
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: MediaQuery.of(sheetContext).size.height * 0.55,
                      child: ListView.separated(
                        itemCount: groups.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final group = groups[index];
                          return _CategoryRowItem(
                            label: group.name,
                            icon: _groupIcon(group),
                            selected: selectedSlug == group.slug,
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _selectGroup(group);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  IconData _groupIcon(ServiceGroupListItem group) {
    final key = '${group.slug} ${group.name}'.toLowerCase();
    if (key.contains('mong') || key.contains('nail')) {
      return Icons.back_hand_outlined;
    }
    if (key.contains('toc') || key.contains('hair')) {
      return Icons.content_cut;
    }
    if (key.contains('da') || key.contains('skin')) {
      return Icons.water_drop_outlined;
    }
    if (key.contains('co-the') || key.contains('body')) {
      return Icons.spa_outlined;
    }
    if (key.contains('mi') || key.contains('may')) {
      return Icons.visibility_outlined;
    }
    if (key.contains('trang-diem') || key.contains('makeup')) {
      return Icons.brush_outlined;
    }
    if (key.contains('spa')) {
      return Icons.local_florist_outlined;
    }
    return Icons.grid_view_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(heroServiceGroupListProvider);
    final activeProvince = ref.watch(selectedProvinceProvider).valueOrNull;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Dịch vụ'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed:
                () => showServiceFilterSheet(
                  context,
                  initial: _filters,
                  onApply: _applyFilters,
                ),
            icon: Badge(
              isLabelVisible: _filters.hasActiveFilters,
              smallSize: 8,
              child: const Icon(Icons.filter_list),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(page: 1, reset: true),
        child: _buildBody(
          groupsAsync: groupsAsync,
          activeProvinceName: activeProvince?.name,
        ),
      ),
    );
  }

  Widget _buildBody({
    required AsyncValue<List<ServiceGroupListItem>> groupsAsync,
    required String? activeProvinceName,
  }) {
    if (_loading && _items.isEmpty) {
      return const XNiceListLoadingSkeleton();
    }
    if (_error != null && _items.isEmpty) {
      return ListView(
        children: [Padding(padding: EdgeInsets.all(24), child: Text(_error!))],
      );
    }

    final visible = _visibleItems;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Khám phá dịch vụ làm đẹp',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bạn muốn chăm sóc điều gì?',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.navy.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Tìm chuyên viên, dịch vụ hoặc địa điểm',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: AppColors.navy.withValues(alpha: 0.08),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: AppColors.navy.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                ),
                if (activeProvinceName != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          activeProvinceName,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: groupsAsync.when(
            loading:
                () => const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: SizedBox(
                    height: 56,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
            error: (_, __) => const SizedBox.shrink(),
            data: (groups) {
              if (groups.isEmpty) return const SizedBox.shrink();
              final selectedGroup = groups.firstWhere(
                (g) => g.slug == _filters.serviceGroupSlug,
                orElse:
                    () => const ServiceGroupListItem(
                      id: '',
                      name: 'Tất cả',
                      slug: '',
                    ),
              );
              final selectedLabel =
                  _filters.serviceGroupSlug == null
                      ? 'Tất cả'
                      : selectedGroup.name;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: InkWell(
                  onTap: () => _openCategoryDrawer(groups),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.navy.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _primaryGreen.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.grid_view_rounded,
                            color: _primaryGreen,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Danh mục',
                                style: Theme.of(
                                  context,
                                ).textTheme.labelMedium?.copyWith(
                                  color: AppColors.navy.withValues(alpha: 0.65),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                selectedLabel,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleSmall?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Tổng số dịch vụ ${_searchQuery.isEmpty ? _totalRecords : visible.length}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_filters.serviceGroupSlug != null)
                  TextButton(
                    onPressed: () => _selectGroup(null),
                    child: const Text('Xóa nhóm'),
                  ),
              ],
            ),
          ),
        ),
        if (visible.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('Không có dịch vụ phù hợp')),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => ServiceCard(service: visible[index]),
              childCount: visible.length,
            ),
          ),
        if (_hasMore && _searchQuery.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child:
                    _loadingMore
                        ? const CircularProgressIndicator()
                        : OutlinedButton(
                          onPressed: () => _load(page: _page + 1, reset: false),
                          child: const Text('Xem thêm'),
                        ),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _CategoryRowItem extends StatelessWidget {
  const _CategoryRowItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color:
              selected
                  ? _primaryGreen.withValues(alpha: 0.08)
                  : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                selected
                    ? _primaryGreen
                    : AppColors.navy.withValues(alpha: 0.08),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected ? _primaryGreen : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected ? Colors.white : AppColors.navy,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: _primaryGreen,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
