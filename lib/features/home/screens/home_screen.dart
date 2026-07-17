import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xnice/xnice_sheets.dart';
import '../../../core/widgets/xnice/xnice_toast.dart';
import '../mock/xnice_home_mock_data.dart';
import '../providers/home_providers.dart';
import '../widgets/home_hero_section.dart';
import '../widgets/home_content_section_registry.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _searchPlaceholder = 'Tìm Dịch vụ, Chuyên viên hoặc Địa điểm...';

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showCompactSearch = ValueNotifier(false);

  String _city = XNiceHomeMockData.city;
  String? _searchQuery;
  bool _didUnfocusOnCurrentScroll = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _showCompactSearch.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    if (offset > 0 && !_didUnfocusOnCurrentScroll) {
      FocusManager.instance.primaryFocus?.unfocus();
      _didUnfocusOnCurrentScroll = true;
    } else if (offset <= 0 && _didUnfocusOnCurrentScroll) {
      _didUnfocusOnCurrentScroll = false;
    }

    final visible = _scrollController.offset > 66;
    if (_showCompactSearch.value != visible) {
      _showCompactSearch.value = visible;
    }
  }

  Future<void> _openCitySheet() async {
    final city = await showXNiceCitySheet(context, currentCity: _city);
    if (!mounted || city == null) return;
    setState(() => _city = city);
    showXNiceToast(context, 'Đang hiển thị khu vực: $_city');
  }

  Future<void> _openSearchSheet([List<String>? quickKeywords]) async {
    final result = await showXNiceSearchSheet(
      context,
      initialQuery: _searchQuery ?? '',
      requestKeyboard: false,
      quickKeywords: quickKeywords,
    );
    if (!mounted || result == null || result.isEmpty) return;
    setState(() => _searchQuery = result);
    showXNiceToast(context, 'Tìm kiếm: $result');
  }

  Future<void> _openFilterSheet() async {
    final applied = await showXNiceFilterSheet(context);
    if (!mounted) return;
    if (applied) {
      showXNiceToast(context, 'Đã áp dụng bộ lọc');
    }
  }


  List<Widget> _buildContentBlockSlivers(
    WidgetRef ref,
    List<String>? quickKeywords,
  ) {
    final blocks = ref.watch(homeContentBlocksProvider).valueOrNull ?? const [];
    final actions = HomeSectionActions(
      onServiceTap: () => _openSearchSheet(quickKeywords),
      onDateTap: () => showXNiceToast(context, 'TODO: date picker'),
      onTimeTap: () => showXNiceToast(context, 'TODO: time picker'),
      onStaffTap: () => context.push('/search?tab=staff'),
      onSubmit: () => context.push('/search'),
      quickKeywords: quickKeywords,
    );
    final sections = buildHomeContentSections(
      blocks: blocks,
      ref: ref,
      actions: actions,
    );

    return [
      for (final section in sections) ...[
        SliverToBoxAdapter(child: section),
        const SliverToBoxAdapter(child: SizedBox(height: 48)),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final quickKeywords =
        ref.watch(searchSheetQuickKeywordsProvider).valueOrNull;
    final displayQuery =
        (_searchQuery == null || _searchQuery!.trim().isEmpty)
            ? _searchPlaceholder
            : _searchQuery!;
    return ColoredBox(
      color: AppColors.bg,
      child: SizedBox.expand(
        child: Stack(
          children: [
            CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: HomeHeroSection(
                    city: _city,
                    onCityTap: _openCitySheet,
                    onSearchTap: () => _openSearchSheet(quickKeywords),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ..._buildContentBlockSlivers(ref, quickKeywords),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _showCompactSearch,
              builder: (context, visible, child) {
                return AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  top: visible ? MediaQuery.of(context).padding.top + 8 : -64,
                  left: 12,
                  right: 12,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: visible ? 1 : 0,
                    child: _CompactSearchBar(
                      query: displayQuery,
                      onQueryTap: () => _openSearchSheet(quickKeywords),
                      onFilterTap: _openFilterSheet,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.query,
    required this.onQueryTap,
    required this.onFilterTap,
  });

  final String query;
  final VoidCallback onQueryTap;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: onQueryTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search,
                        size: 19,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          query,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onFilterTap,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Icon(Icons.tune_rounded, color: AppColors.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactSearchBar extends StatelessWidget {
  const _CompactSearchBar({
    required this.query,
    required this.onQueryTap,
    required this.onFilterTap,
  });

  final String query;
  final VoidCallback onQueryTap;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: _SearchRow(
          query: query,
          onQueryTap: onQueryTap,
          onFilterTap: onFilterTap,
        ),
      ),
    );
  }
}
