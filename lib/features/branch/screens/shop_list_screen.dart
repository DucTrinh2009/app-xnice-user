import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xnice/xnice_brand_logo.dart';
import '../../../core/widgets/xnice/xnice_loading_skeleton.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../../home/providers/home_providers.dart';
import '../../location/widgets/province_selector_sheet.dart';
import '../../search/providers/search_schedule_date_provider.dart';
import '../../service/models/service_group_models.dart';
import '../models/branch_list_filters.dart';
import '../models/branch_list_models.dart';
import '../widgets/branch_card.dart';
import '../widgets/shop_filter_sheet.dart';

class ShopListScreen extends ConsumerStatefulWidget {
  const ShopListScreen({super.key});

  @override
  ConsumerState<ShopListScreen> createState() => _ShopListScreenState();
}

class _ShopListScreenState extends ConsumerState<ShopListScreen> {
  BranchListFilters _filters = const BranchListFilters();
  final _items = <BranchListItem>[];
  int _page = 1;
  int _totalRecords = 0;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  static const _pageSize = 6;

  @override
  void initState() {
    super.initState();
    _syncProvinceFromGlobal();
    _load(page: 1, reset: true);
  }

  void _syncProvinceFromGlobal() {
    final province = ref.read(selectedProvinceProvider).valueOrNull;
    if (province != null) {
      _filters = _filters.copyWith(provinceId: province.id);
    }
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
      final api = await ref.read(branchApiServiceProvider.future);
      final result = await api.listBranches(
        provinceId: _filters.provinceId,
        partnerType: _filters.partnerType,
        sortBy: _filters.sortBy,
        keyword: _filters.keyword,
        page: page,
        pageSize: _pageSize,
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
          final seen = _items.map((e) => e.id).toSet();
          _items.addAll(result.items.where((e) => !seen.contains(e.id)));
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

  void _applyFilters(BranchListFilters filters) {
    setState(() => _filters = filters);
    _syncGlobalProvince(filters.provinceId);
    _load(page: 1, reset: true);
  }

  void _syncGlobalProvince(String? provinceId) {
    if (provinceId == null) {
      ref.read(selectedProvinceProvider.notifier).clear();
      return;
    }
    final provinces = ref.read(provinceListProvider).valueOrNull ?? [];
    for (final p in provinces) {
      if (p.id == provinceId) {
        ref.read(selectedProvinceProvider.notifier).select(p);
        return;
      }
    }
  }

  void _onProvinceChanged(String? provinceId) {
    if (_filters.provinceId == provinceId) return;
    _applyFilters(
      provinceId == null
          ? _filters.copyWith(clearProvince: true)
          : _filters.copyWith(provinceId: provinceId),
    );
  }

  Future<void> _openServiceGroupPicker(
    List<ServiceGroupListItem> groups,
  ) async {
    final picked = await showModalBottomSheet<ServiceGroupListItem?>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: const Text('Tất cả dịch vụ'),
                onTap: () => Navigator.pop(context, null),
              ),
              for (final group in groups)
                ListTile(
                  title: Text(group.name),
                  onTap: () => Navigator.pop(context, group),
                ),
            ],
          ),
        );
      },
    );
    if (!mounted || picked == null) return;
    context.push('/service/${picked.slug}');
  }

  Future<void> _openDatePicker() async {
    final current =
        ref.read(searchScheduleDateProvider).valueOrNull ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    await ref.read(searchScheduleDateProvider.notifier).setDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedProvinceProvider, (previous, next) {
      final provinceId = next.valueOrNull?.id;
      if (_filters.provinceId != provinceId) {
        _onProvinceChanged(provinceId);
      }
    });

    final province = ref.watch(selectedProvinceProvider).valueOrNull;
    final scheduleDate = ref.watch(searchScheduleDateProvider).valueOrNull;
    final groupsAsync = ref.watch(heroServiceGroupListProvider);
    final provinceLabel = province?.name ?? 'Ở đâu?';
    final scheduleDateLabel = formatSearchScheduleDateLabel(scheduleDate);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: RefreshIndicator(
        onRefresh: () => _load(page: 1, reset: true),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _ShopListHero(
                provinceLabel: provinceLabel,
                scheduleDateLabel: scheduleDateLabel,
                serviceLabel: 'Dịch vụ',
                onBack:
                    () =>
                        context.canPop() ? context.pop() : context.go('/'),
                onProvinceTap: () => showProvinceSelector(context),
                onServiceTap:
                    () => groupsAsync.whenOrNull(
                      data: (groups) => _openServiceGroupPicker(groups),
                    ),
                onTimeTap: _openDatePicker,
              ),
            ),
            SliverToBoxAdapter(
              child: _ResultCountBar(
                totalRecords: _totalRecords,
                hasActiveFilters: _filters.hasActiveFilters,
                onFilterTap:
                    () => showShopFilterSheet(
                      context,
                      initial: _filters,
                      onApply: _applyFilters,
                    ),
              ),
            ),
            ..._buildListSlivers(),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildListSlivers() {
    if (_loading && _items.isEmpty) {
      return const [SliverFillRemaining(child: XNiceListLoadingSkeleton())];
    }

    if (_error != null && _items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Không tải được danh sách tiệm',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => _load(page: 1, reset: true),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    if (_items.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text('Không có tiệm phù hợp')),
        ),
      ];
    }

    return [
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => BranchCard(branch: _items[index]),
          childCount: _items.length,
        ),
      ),
      if (_hasMore)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child:
                  _loadingMore
                      ? const CircularProgressIndicator()
                      : OutlinedButton(
                        onPressed: () => _load(page: _page + 1, reset: false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(200, 44),
                          side: BorderSide(
                            color: AppColors.primary.withValues(alpha: 0.35),
                          ),
                          foregroundColor: AppColors.primary,
                        ),
                        child: const Text('Xem thêm'),
                      ),
            ),
          ),
        ),
    ];
  }
}

class _ShopListHero extends StatelessWidget {
  const _ShopListHero({
    required this.provinceLabel,
    required this.scheduleDateLabel,
    required this.serviceLabel,
    required this.onBack,
    required this.onProvinceTap,
    required this.onServiceTap,
    required this.onTimeTap,
  });

  final String provinceLabel;
  final String scheduleDateLabel;
  final String serviceLabel;
  final VoidCallback onBack;
  final VoidCallback onProvinceTap;
  final VoidCallback? onServiceTap;
  final VoidCallback onTimeTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 372),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/brand/background-home.png'),
                  fit: BoxFit.cover,
                  alignment: Alignment(-0.4, 1.0),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.28),
                    Colors.black.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.42, 1],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 8,
              16,
              32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const XNiceBrandLogo(height: 24, light: true),
                    const Spacer(),
                    _HeroProvinceChip(
                      label: provinceLabel,
                      onTap: onProvinceTap,
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                const Text(
                  'Danh sách tiệm',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(
                        color: Color(0x66000000),
                        blurRadius: 8,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Bạn muốn chăm sóc điều gì?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(
                        color: Color(0x66000000),
                        blurRadius: 6,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F2B333E),
                        blurRadius: 48,
                        offset: Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _HeroFilterField(
                        icon: Icons.spa_outlined,
                        label: serviceLabel,
                        placeholder: 'Dịch vụ',
                        onTap: onServiceTap,
                      ),
                      const SizedBox(height: 8),
                      _HeroFilterField(
                        icon: Icons.place_outlined,
                        label: provinceLabel,
                        placeholder: 'Ở đâu?',
                        onTap: onProvinceTap,
                      ),
                      const SizedBox(height: 8),
                      _HeroFilterField(
                        icon: Icons.access_time_rounded,
                        label: scheduleDateLabel,
                        placeholder: 'Khi nào?',
                        onTap: onTimeTap,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _RainbowHeroCurve(),
          ),
        ],
      ),
    );
  }
}

class _HeroProvinceChip extends StatelessWidget {
  const _HeroProvinceChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroFilterField extends StatelessWidget {
  const _HeroFilterField({
    required this.icon,
    required this.label,
    required this.placeholder,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String placeholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final display = label == placeholder ? placeholder : label;
    final isPlaceholder = label == placeholder;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  display,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                        isPlaceholder ? AppColors.textSecondary : AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RainbowHeroCurve extends StatelessWidget {
  const _RainbowHeroCurve();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 23,
      width: double.infinity,
      child: CustomPaint(painter: _RainbowCurvePainter()),
    );
  }
}

class _RainbowCurvePainter extends CustomPainter {
  static const _rainbowColors = [
    Color(0xFFFF5F6D),
    Color(0xFFFFC371),
    Color(0xFFF9F871),
    Color(0xFF52FFA8),
    Color(0xFF63C7FF),
    Color(0xFFC56CFF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final curvePath =
        Path()
          ..moveTo(0, h)
          ..cubicTo(w * 0.25, h * 0.217, w * 0.75, h * 0.217, w, h);

    final fillPath =
        Path()
          ..moveTo(0, h)
          ..cubicTo(w * 0.25, h * 0.217, w * 0.75, h * 0.217, w, h)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
    canvas.drawPath(fillPath, Paint()..color = AppColors.bg);

    final gradient = LinearGradient(colors: _rainbowColors).createShader(
      Rect.fromLTWH(0, 0, w, h),
    );

    for (final stroke in [
      (10.0, 4.0, 0.9),
      (18.0, 10.0, 0.52),
      (28.0, 16.0, 0.35),
    ]) {
      final paint =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke.$1
            ..shader = gradient
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke.$2)
            ..color = Colors.white.withValues(alpha: stroke.$3);
      canvas.drawPath(curvePath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ResultCountBar extends StatelessWidget {
  const _ResultCountBar({
    required this.totalRecords,
    required this.hasActiveFilters,
    required this.onFilterTap,
  });

  final int totalRecords;
  final bool hasActiveFilters;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final countLabel = NumberFormat.decimalPattern('vi').format(totalRecords);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    const TextSpan(text: 'Tổng số địa điểm '),
                    TextSpan(
                      text: countLabel,
                      style: const TextStyle(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
            Material(
              color:
                  hasActiveFilters
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.primary.withValues(alpha: 0.1),
              shape: CircleBorder(
                side: BorderSide(
                  color:
                      hasActiveFilters
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onFilterTap,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.filter_list,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      if (hasActiveFilters)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
