import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/discovery_constants.dart';
import '../../../core/utils/media_url.dart';
import '../../../core/widgets/safe_screen_body.dart';
import '../../../core/widgets/xnice/xnice_brand_logo.dart';
import '../../../core/widgets/xnice/xnice_sheets.dart';
import '../../branch/models/branch_list_models.dart';
import '../../branch/widgets/branch_card.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../../home/widgets/home_cards.dart';
import '../../location/widgets/province_selector_sheet.dart';
import '../models/search_models.dart';
import '../providers/search_schedule_date_provider.dart';

const _searchTabs = ['all', 'branches', 'services', 'staff'];

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  List<SearchQueryBranchItem> _branchResults = [];
  List<SearchQueryServiceItem> _serviceResults = [];
  List<SearchQueryStaffItem> _staffResults = [];
  bool _loading = false;
  bool _searched = false;
  String? _error;
  String _fallbackTab = 'all';
  String _query = '';
  String? _lastRequestedKey;

  @override
  void dispose() {
    super.dispose();
  }

  String _tabFromLocation() {
    final uri = GoRouterState.of(context).uri;
    final tab = uri.queryParameters['tab'];
    if (_searchTabs.contains(tab)) return tab!;
    return _fallbackTab;
  }

  Future<void> _openSearchSheet() async {
    final result = await showXNiceSearchSheet(
      context,
      initialQuery: _query,
      requestKeyboard: false,
    );
    if (!mounted || result == null || result.isEmpty) return;
    _query = result;
    await _runSearch(result);
  }

  Future<void> _runSearch(
    String raw, {
    String? tab,
    String? provinceId,
    String? countryId,
    int? pageSize,
    bool allowEmptyWithProvince = false,
  }) async {
    final q = raw.trim();
    if (q.isEmpty && !(allowEmptyWithProvince && provinceId != null)) return;
    final activeTab = tab ?? _tabFromLocation();
    setState(() {
      _loading = true;
      _error = null;
      _searched = true;
      _fallbackTab = activeTab;
      _query = q;
    });
    try {
      final api = await ref.read(searchApiServiceProvider.future);
      final result = await api.query(
        q: q,
        tab: activeTab,
        provinceId:
            provinceId ?? ref.read(selectedProvinceProvider).valueOrNull?.id,
        countryId:
            countryId ??
            ref.read(selectedProvinceProvider).valueOrNull?.countryId ??
            kDefaultCountryId,
        pageSize: pageSize ?? 10,
      );
      if (!mounted) return;
      setState(() {
        _branchResults = result.branches;
        _serviceResults = result.services;
        _staffResults = result.staff;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Không tìm được kết quả';
        _branchResults = [];
        _serviceResults = [];
        _staffResults = [];
      });
    }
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
    final routeQuery =
        GoRouterState.of(context).uri.queryParameters['q']?.trim() ?? '';
    if (routeQuery.isNotEmpty && routeQuery != _query) {
      _query = routeQuery;
    }
    final activeTab = _tabFromLocation();
    final province = ref.watch(selectedProvinceProvider).valueOrNull;
    final scheduleDate = ref.watch(searchScheduleDateProvider).valueOrNull;
    final scheduleDateLabel = formatSearchScheduleDateLabel(scheduleDate);
    final countryId = province?.countryId ?? kDefaultCountryId;
    final totalCount =
        _branchResults.length + _serviceResults.length + _staffResults.length;
    _scheduleSearchIfNeeded(
      query: _query,
      activeTab: activeTab,
      provinceId: province?.id,
      countryId: countryId,
    );
    return SafeScreenBody(
      bottom: false,
      child: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.bg),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _SearchHero(
                query: _query,
                provinceLabel: province?.name ?? 'Địa điểm',
                scheduleDateLabel: scheduleDateLabel,
                onSearchTap: _openSearchSheet,
                onProvinceTap: () => showProvinceSelector(context),
                onTimeTap: _openDatePicker,
              ),
            ),
            SliverToBoxAdapter(
              child: _SearchResultsHeading(
                provinceLabel: province?.name ?? 'Hà Nội',
              ),
            ),
            SliverToBoxAdapter(
              child: _TabStrip(
                activeTab: activeTab,
                totalCount: totalCount,
                branchCount: _branchResults.length,
                serviceCount: _serviceResults.length,
                staffCount: _staffResults.length,
                onTabChanged: (tab) {
                  _fallbackTab = tab;
                  final params =
                      Uri(
                        queryParameters: {
                          if (_query.isNotEmpty) 'q': _query,
                          if (tab != 'all') 'tab': tab,
                        },
                      ).query;
                  context.replace('/search${params.isEmpty ? '' : '?$params'}');
                  if (_query.isNotEmpty) {
                    _runSearch(_query, tab: tab, countryId: countryId);
                  }
                },
              ),
            ),
            _SearchContent(
              loading: _loading,
              searched: _searched,
              error: _error,
              branchResults: _branchResults,
              serviceResults: _serviceResults,
              staffResults: _staffResults,
            ),
          ],
        ),
      ),
    );
  }

  void _scheduleSearchIfNeeded({
    required String query,
    required String activeTab,
    required String? provinceId,
    required String? countryId,
  }) {
    final key = '$query|$activeTab|${provinceId ?? ''}|${countryId ?? ''}';
    if (_lastRequestedKey == key) return;
    _lastRequestedKey = key;
    if (query.isEmpty && provinceId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        _runSearch(
          query,
          tab: activeTab,
          provinceId: provinceId,
          countryId: countryId,
          allowEmptyWithProvince: true,
        ),
      );
    });
  }
}

class _SearchHero extends StatelessWidget {
  const _SearchHero({
    required this.query,
    required this.provinceLabel,
    required this.scheduleDateLabel,
    required this.onSearchTap,
    required this.onProvinceTap,
    required this.onTimeTap,
  });

  final String query;
  final String provinceLabel;
  final String scheduleDateLabel;
  final VoidCallback onSearchTap;
  final VoidCallback onProvinceTap;
  final VoidCallback onTimeTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/brand/background-home.png'),
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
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
                    Colors.black.withValues(alpha: 0.14),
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
              MediaQuery.of(context).padding.top + 18,
              16,
              18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const XNiceBrandLogo(height: 24, light: true),
                    const Spacer(),
                    _CityChip(label: provinceLabel, onTap: onProvinceTap),
                  ],
                ),
                const SizedBox(height: 48),
                const Text(
                  'Tìm kiếm',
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
                const SizedBox(height: 60),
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
                const SizedBox(height: 16),
                _SearchFieldRow(
                  icon: Icons.search_rounded,
                  hintText: 'Tìm chuyên viên, dịch vụ hoặc địa điểm',
                  value: query,
                  onTap: onSearchTap,
                  trailingIcon: query.isEmpty ? null : Icons.close_rounded,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SearchFieldRow(
                        icon: Icons.place_outlined,
                        hintText: provinceLabel,
                        value: provinceLabel,
                        onTap: onProvinceTap,
                        trailingIcon: Icons.close_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SearchFieldRow(
                        icon: Icons.access_time_rounded,
                        hintText: 'Khi nào?',
                        value: scheduleDateLabel,
                        onTap: onTimeTap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

class _SearchResultsHeading extends StatelessWidget {
  const _SearchResultsHeading({required this.provinceLabel});

  final String provinceLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
      child: Text(
        'Cửa hàng tại $provinceLabel',
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CityChip extends StatelessWidget {
  const _CityChip({required this.label, required this.onTap});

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
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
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

class _SearchFieldRow extends StatelessWidget {
  const _SearchFieldRow({
    required this.icon,
    required this.hintText,
    required this.value,
    required this.onTap,
    this.trailingIcon,
  });

  final IconData icon;
  final String hintText;
  final String value;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value.isEmpty ? hintText : value,
                  style: TextStyle(
                    color:
                        value.isEmpty ? AppColors.textSecondary : AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, color: AppColors.textSecondary, size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TabStrip extends StatelessWidget {
  const _TabStrip({
    required this.activeTab,
    required this.totalCount,
    required this.branchCount,
    required this.serviceCount,
    required this.staffCount,
    required this.onTabChanged,
  });

  final String activeTab;
  final int totalCount;
  final int branchCount;
  final int serviceCount;
  final int staffCount;
  final ValueChanged<String> onTabChanged;

  @override
  Widget build(BuildContext context) {
    const tabs = [
      ('all', 'Tất cả'),
      ('branches', 'Địa điểm'),
      ('services', 'Dịch vụ'),
      ('staff', 'Chuyên viên'),
    ];
    int countFor(String key) {
      if (key == 'branches') return branchCount;
      if (key == 'services') return serviceCount;
      if (key == 'staff') return staffCount;
      return totalCount;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final tab in tabs)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('${tab.$2} (${countFor(tab.$1)})'),
                  selected: activeTab == tab.$1,
                  selectedColor: const Color(0xFFE9FBFD),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color:
                        activeTab == tab.$1
                            ? AppColors.brand
                            : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide(
                    color:
                        activeTab == tab.$1 ? AppColors.brand : AppColors.line,
                  ),
                  onSelected: (_) => onTabChanged(tab.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchContent extends StatelessWidget {
  const _SearchContent({
    required this.loading,
    required this.searched,
    required this.error,
    required this.branchResults,
    required this.serviceResults,
    required this.staffResults,
  });

  final bool loading;
  final bool searched;
  final String? error;
  final List<SearchQueryBranchItem> branchResults;
  final List<SearchQueryServiceItem> serviceResults;
  final List<SearchQueryStaffItem> staffResults;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (error != null) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: _EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Không tìm được kết quả',
            message: 'Thử từ khóa khác hoặc đổi khu vực tìm kiếm.',
          ),
        ),
      );
    }
    if (!searched) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: _SuggestionState(),
        ),
      );
    }

    final hasAny =
        branchResults.isNotEmpty ||
        serviceResults.isNotEmpty ||
        staffResults.isNotEmpty;
    if (!hasAny) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: _EmptyState(
            icon: Icons.search_rounded,
            title: 'Không có kết quả',
            message: 'Bạn có thể thử tên dịch vụ, tiệm hoặc chuyên viên khác.',
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 24),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          if (branchResults.isNotEmpty) ...[
            const _GroupHeader(title: 'Địa điểm'),
            for (final item in branchResults)
              BranchCard(
                branch: BranchListItem(
                  id: item.id,
                  slug: item.slug,
                  code: item.code,
                  branchUrl: '',
                  name: item.name,
                  address: item.address,
                  avatar: item.avatar,
                  partnerType: 'business',
                  totalBookingCount: 0,
                  totalLikeCount: 0,
                  totalViewCount: 0,
                  isHeadOffice: false,
                  services: item.services,
                ),
              ),
          ],
          if (serviceResults.isNotEmpty) ...[
            const _GroupHeader(title: 'Dịch vụ'),
            for (var i = 0; i < serviceResults.length; i++)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 16),
                child: _SearchServiceResultCard(item: serviceResults[i]),
              ),
          ],
          if (staffResults.isNotEmpty) ...[
            const _GroupHeader(title: 'Chuyên viên'),
            for (final item in staffResults)
              HomeStaffCard(
                data: StaffCardData(
                  name: item.name,
                  code: item.code,
                  imageUrl: item.avatar,
                  roleLabel:
                      item.roleTitle?.trim().isNotEmpty == true
                          ? item.roleTitle!
                          : 'Chuyên viên',
                  branchName: item.branchName,
                  branchAddress: item.branchAddress,
                  routePath: '/shop/${item.shopRouteSlug}',
                ),
                onTap: () => context.push('/shop/${item.shopRouteSlug}'),
                compact: true,
              ),
          ],
        ]),
      ),
    );
  }
}

class _SearchServiceResultCard extends StatelessWidget {
  const _SearchServiceResultCard({required this.item});

  final SearchQueryServiceItem item;

  @override
  Widget build(BuildContext context) {
    final image = resolveMediaUrl(item.imageUrl);
    final price = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    ).format(item.basePrice);
    final category = item.groupName.isNotEmpty ? item.groupName : 'Dịch vụ';
    final locationLine = [
      item.brandName,
      if (item.branchAddress != null && item.branchAddress!.trim().isNotEmpty)
        item.branchAddress,
    ].whereType<String>().join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () => context.push('/product/${item.productRouteSlug}'),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child:
                      image == null
                          ? Container(
                            color: AppColors.coralSoft,
                            child: const Icon(
                              Icons.spa_outlined,
                              color: AppColors.coral,
                            ),
                          )
                          : Image.network(image, fit: BoxFit.cover),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 17,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          locationLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          price,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.durationMinutes} phút',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuggestionState extends StatelessWidget {
  const _SuggestionState();

  static const _chips = [
    'nail móng',
    'massage',
    'nối mi',
    'chăm sóc da',
    'cắt tóc',
    'trang điểm',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final chip in _chips)
              ActionChip(
                label: Text(chip),
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.line),
                onPressed:
                    () => context.go(
                      '/search?q=${Uri.encodeQueryComponent(chip)}',
                    ),
              ),
          ],
        ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.brand, size: 42),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
