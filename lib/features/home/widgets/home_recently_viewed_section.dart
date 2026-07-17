import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/interact/build_interact_list_request.dart';
import '../../../core/interact/interact_models.dart';
import '../../../core/interact/interact_providers.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/media_url.dart';
import '../../auth/providers/auth_notifier.dart';

class HomeRecentlyViewedSection extends ConsumerStatefulWidget {
  const HomeRecentlyViewedSection({super.key});

  @override
  ConsumerState<HomeRecentlyViewedSection> createState() =>
      _HomeRecentlyViewedSectionState();
}

class _HomeRecentlyViewedSectionState
    extends ConsumerState<HomeRecentlyViewedSection> {
  InteractListMode _mode = InteractListMode.viewed;
  List<InteractDisplayItem> _items = [];
  bool _loading = true;
  bool _shouldRender = false;

  String _t(String key) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('home', 'sections.$key') ?? key;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loggedIn = ref.read(authProvider).session != null;
    if (!loggedIn) {
      setState(() {
        _loading = false;
        _shouldRender = false;
      });
      return;
    }

    final storage = await ref.read(interactLocalStorageProvider.future);
    if (!storage.hasLocalEntries()) {
      setState(() {
        _loading = false;
        _shouldRender = false;
      });
      return;
    }

    final requestItems =
        buildInteractListRequestItems(storage, _mode, maxItems: 8);
    if (requestItems.isEmpty) {
      setState(() {
        _loading = false;
        _shouldRender = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _shouldRender = true;
    });

    try {
      final locale = ref.read(localeProvider).valueOrNull;
      final lang = locale?.languageCode == 'en' ? 'en' : 'vi';
      final api = await ref.read(interactApiServiceProvider.future);
      final result = await api.fetchListForUser(items: requestItems, lang: lang);
      if (!mounted) return;
      setState(() {
        _items = result.items;
        _loading = false;
        _shouldRender = result.items.isNotEmpty;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _items = [];
          _loading = false;
          _shouldRender = false;
        });
      }
    }
  }

  void _setMode(InteractListMode mode) {
    setState(() => _mode = mode);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldRender && !_loading) return const SizedBox.shrink();
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _t('recentlyViewed'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                ),
              ),
              _ModeSwitch(
                isLiked: _mode == InteractListMode.liked,
                viewedLabel: _t('tabViewed'),
                likedLabel: _t('tabLiked'),
                onModeChanged: (liked) => _setMode(
                  liked ? InteractListMode.liked : InteractListMode.viewed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = _items[index];
                return switch (item) {
                  InteractDisplayBranch(:final item) => _Card(
                      imageUrl: item.imageUrl ?? item.avatarUrl,
                      title: item.displayName,
                      subtitle: item.address,
                      onTap: () =>
                          context.push('/shop/${item.shopRouteSlug}'),
                    ),
                  InteractDisplayService(:final item) => _Card(
                      imageUrl: item.serviceBanner ?? item.serviceAvatar,
                      title: item.serviceName,
                      subtitle:
                          '${item.branchName} · ${currency.format(item.basePrice)}',
                      onTap: () => context
                          .push('/product/${item.productRouteSlug}'),
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.imageUrl,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final String? imageUrl;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final resolved = resolveMediaUrl(imageUrl);
    return SizedBox(
      width: 160,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child:
                    resolved != null
                        ? Image.network(resolved, fit: BoxFit.cover)
                        : Container(color: AppColors.brandSoft),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
        color: AppColors.brandSoft,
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color:
                selected
                    ? Colors.white
                    : AppColors.ink.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}
