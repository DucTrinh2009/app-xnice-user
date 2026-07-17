import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/interact/build_interact_list_request.dart';
import '../../../core/interact/interact_constants.dart';
import '../../../core/interact/interact_models.dart';
import '../../../core/interact/interact_providers.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/media_url.dart';
import '../../booking/providers/booking_dependencies.dart';

const _xniceCyan = Color(0xFF00B8D9);
const _xniceCyanSoft = Color(0xFFE6F9FC);

class ProfileRecentInteractionsSection extends ConsumerStatefulWidget {
  const ProfileRecentInteractionsSection({super.key, required this.enabled});

  final bool enabled;

  @override
  ConsumerState<ProfileRecentInteractionsSection> createState() =>
      _ProfileRecentInteractionsSectionState();
}

class _ProfileRecentInteractionsSectionState
    extends ConsumerState<ProfileRecentInteractionsSection> {
  InteractListMode _mode = InteractListMode.viewed;
  int _page = 1;
  List<InteractDisplayItem> _items = [];
  bool _loading = false;
  bool _hasLocalEntries = false;
  int _pageCount = 1;
  int _totalRecords = 0;

  String _t(String key, [Map<String, Object>? params]) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t(
          'common',
          'profilePage.overview.recentInteractions.$key',
          params,
        ) ??
        key;
  }

  String _sectionT(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('home', 'sections.$key') ?? key;
  }

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _load();
  }

  @override
  void didUpdateWidget(covariant ProfileRecentInteractionsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) _load();
  }

  Future<void> _load() async {
    if (!widget.enabled) return;

    final storage = await ref.read(interactLocalStorageProvider.future);
    final hasLocal = storage.hasLocalEntries();
    final allItems = buildInteractListRequestItems(storage, _mode);
    final pageCount = (allItems.length / kCustomerInteractListPageSize)
        .ceil()
        .clamp(1, 999);
    final safePage = _page.clamp(1, pageCount);
    final start = (safePage - 1) * kCustomerInteractListPageSize;
    final requestItems =
        allItems
            .skip(start)
            .take(kCustomerInteractListPageSize)
            .toList()
            .asMap()
            .entries
            .map(
              (e) => InteractListRequestItem(
                id: e.value.id,
                type: e.value.type,
                viTri: e.key + 1,
              ),
            )
            .toList();

    setState(() {
      _hasLocalEntries = hasLocal;
      _pageCount = pageCount;
      _totalRecords = allItems.length;
      _page = safePage;
      _loading = requestItems.isNotEmpty;
    });

    if (requestItems.isEmpty) {
      setState(() {
        _items = [];
        _loading = false;
      });
      return;
    }

    try {
      final customerApi = await ref.read(customerApiServiceProvider.future);
      final token = await customerApi.getAccessToken();
      if (token == null) {
        setState(() {
          _items = [];
          _loading = false;
        });
        return;
      }
      final locale = ref.read(localeProvider).valueOrNull;
      final lang = locale?.languageCode == 'en' ? 'en' : 'vi';
      final interactApi = await ref.read(interactApiServiceProvider.future);
      final result = await interactApi.fetchCustomerInteractList(
        bearerToken: token,
        items: requestItems,
        lang: lang,
      );
      if (mounted) {
        setState(() {
          _items = result.items;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _items = [];
          _loading = false;
        });
      }
    }
  }

  void _setMode(InteractListMode mode) {
    setState(() {
      _mode = mode;
      _page = 1;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _t('title'),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ),
              _ModeSwitch(
                isLiked: _mode == InteractListMode.liked,
                viewedLabel: _sectionT('tabViewed'),
                likedLabel: _sectionT('tabLiked'),
                onModeChanged:
                    (liked) => _setMode(
                      liked ? InteractListMode.liked : InteractListMode.viewed,
                    ),
              ),
            ],
          ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (!_hasLocalEntries || _totalRecords == 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              _t('empty'),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          )
        else if (_items.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              _t('empty'),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          )
        else ...[
          ..._items.map(_itemTile),
          if (_pageCount > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed:
                        _page > 1
                            ? () {
                              setState(() => _page -= 1);
                              _load();
                            }
                            : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    _t('pageLabel', {'page': _page, 'pageCount': _pageCount}),
                  ),
                  IconButton(
                    onPressed:
                        _page < _pageCount
                            ? () {
                              setState(() => _page += 1);
                              _load();
                            }
                            : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _itemTile(InteractDisplayItem item) {
    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return switch (item) {
      InteractDisplayBranch(:final item) => Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundImage:
                resolveMediaUrl(item.avatarUrl ?? item.imageUrl) != null
                    ? NetworkImage(
                      resolveMediaUrl(item.avatarUrl ?? item.imageUrl)!,
                    )
                    : null,
            child:
                item.avatarUrl == null && item.imageUrl == null
                    ? const Icon(Icons.store)
                    : null,
          ),
          title: Text(item.displayName),
          subtitle: item.address != null ? Text(item.address!) : null,
          onTap: () => context.push('/shop/${item.shopRouteSlug}'),
        ),
      ),
      InteractDisplayService(:final item) => Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundImage:
                resolveMediaUrl(item.serviceAvatar ?? item.serviceBanner) !=
                        null
                    ? NetworkImage(
                      resolveMediaUrl(
                        item.serviceAvatar ?? item.serviceBanner,
                      )!,
                    )
                    : null,
            child:
                item.serviceAvatar == null && item.serviceBanner == null
                    ? const Icon(Icons.spa)
                    : null,
          ),
          title: Text(item.serviceName),
          subtitle: Text(
            '${item.branchName} · ${currency.format(item.basePrice)}',
          ),
          onTap: () => context.push('/product/${item.productRouteSlug}'),
        ),
      ),
    };
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.isLiked,
    required this.viewedLabel,
    required this.likedLabel,
    required this.onModeChanged,
  });

  final bool isLiked;
  final String viewedLabel;
  final String likedLabel;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _xniceCyanSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _chip(viewedLabel, !isLiked, () => onModeChanged(false)),
          _chip(likedLabel, isLiked, () => onModeChanged(true)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? _xniceCyan : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color:
                selected
                    ? Colors.white
                    : AppColors.navy.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}
