import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/interact/interact_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/html_text.dart';
import '../../../core/utils/media_url.dart';
import '../../../core/utils/public_key.dart';
import '../../../core/utils/resolve_shop_share_url.dart';
import '../../booking/models/onice_book_models.dart';
import '../../booking/providers/booking_session_provider.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../models/branch_detail_models.dart';
import '../models/branch_service_list_models.dart';
import '../../../core/shell/booking_action_provider.dart';

const _tealGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF84CFA6), Color(0xFF247F70), Color(0xFF1A6356)],
  stops: [0.0, 0.55, 1.0],
);
const _bookAccent = AppColors.accent;

class ShopDetailScreen extends ConsumerStatefulWidget {
  const ShopDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends ConsumerState<ShopDetailScreen> {
  BranchDetail? _branch;
  List<BranchServiceGroup> _serviceGroups = [];
  bool _loading = true;
  String? _error;
  bool _viewRecorded = false;
  int _galleryIndex = 0;
  bool _weeklyExpanded = false;
  final _galleryController = PageController();

  @override
  void dispose() {
    _galleryController.dispose();
    if (ref.read(currentBookingActionProvider) == _openBooking) {
      ref.read(currentBookingActionProvider.notifier).state = null;
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final key = tryDecodeBranchPublicKey(widget.slug);
    if (key == null) {
      setState(() {
        _loading = false;
        _error = 'Liên kết tiệm không hợp lệ';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await ref.read(branchApiServiceProvider.future);
      final branch = await api.getBranchInfo(
        BranchInfoLookup.bySlugCode(slug: key.slug, code: key.code),
      );
      final services = await api.getBranchServices(branch.id);
      if (mounted) {
        setState(() {
          _branch = branch;
          _serviceGroups = groupBranchServices(services.items);
          _loading = false;
        });
        ref.read(currentBookingActionProvider.notifier).state = _openBooking;
        unawaited(_recordViewIfNeeded(branch.id));
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error =
              e.statusCode == 404
                  ? 'Không tìm thấy tiệm'
                  : 'Không tải được thông tin tiệm';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Không tải được thông tin tiệm';
        });
      }
    }
  }

  Future<void> _recordViewIfNeeded(String branchId) async {
    if (_viewRecorded) return;
    _viewRecorded = true;
    try {
      final storage = await ref.read(interactLocalStorageProvider.future);
      if (storage.hasRecentViewBranch(branchId)) return;
      final api = await ref.read(interactApiServiceProvider.future);
      await api.saveBranchInteract(branchId: branchId, view: true);
      storage.rememberViewedBranch(branchId);
    } catch (_) {}
  }

  Future<void> _recordShare(String branchId) async {
    try {
      final api = await ref.read(interactApiServiceProvider.future);
      await api.saveBranchInteract(branchId: branchId, share: true);
    } catch (_) {}
  }

  void _copyShareLink() {
    final branch = _branch;
    if (branch == null) return;
    final link = resolveShopShareUrl(slug: branch.slug, code: branch.code);
    Clipboard.setData(ClipboardData(text: link));
    unawaited(_recordShare(branch.id));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã sao chép liên kết')));
  }

  void _openBooking() {
    final branch = _branch;
    if (branch == null) return;
    if (_serviceGroups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tiệm chưa có dịch vụ đặt lịch')),
      );
      return;
    }
    ref.read(bookingSessionProvider.notifier).setBranch(
          OniceBookBranch(
            id: branch.id,
            slug: branch.slug,
            code: branch.code,
            displayName: branch.name,
            address: branch.address,
            timeZone: branch.timeZone,
          ),
        );
    context.go('/booking/service');
  }

  void _bookSingleService(BranchServiceItem item) {
    final branch = _branch;
    if (branch == null || !item.isOnlineBookable) return;
    ref.read(bookingSessionProvider.notifier)
      ..setBranch(
        OniceBookBranch(
          id: branch.id,
          slug: branch.slug,
          code: branch.code,
          displayName: branch.name,
          address: branch.address,
          timeZone: branch.timeZone,
        ),
      )
      ..setServices([
        OniceBookServiceLine(
          id: item.id,
          name: item.name,
          price: item.basePrice,
          currency: item.currency,
          durationMinutes: item.durationMinutes,
          groupName: item.groupName,
        ),
      ]);
    context.go('/booking/service');
  }

  BranchWorkSchedule? _todaySchedule(List<BranchWorkSchedule> schedules) {
    if (schedules.isEmpty) return null;
    final jsDay = DateTime.now().weekday % 7 + 1;
    for (final s in schedules) {
      if (s.dayOfWeek == jsDay) return s;
    }
    return schedules.first;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _branch == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? 'Lỗi')),
      );
    }

    final branch = _branch!;
    final i18n = AppLocalizations.maybeOf(context);
    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final galleryUrls =
        branch.images.map(resolveMediaUrl).whereType<String>().toList();
    final bannerUrl = resolveMediaUrl(branch.banner);
    final logoUrl = resolveMediaUrl(branch.avatar);
    final sortedSchedules = [...branch.workSchedules]
      ..sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));
    final todaySchedule = _todaySchedule(sortedSchedules);
    final hoursLabel = todaySchedule != null
        ? formatWorkScheduleLine(todaySchedule)
        : null;
    final weeklyDisplayed =
        _weeklyExpanded
            ? sortedSchedules
            : (todaySchedule != null ? [todaySchedule] : sortedSchedules);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _ShopGradientHeader(
            branch: branch,
            logoUrl: logoUrl,
            hoursLabel: hoursLabel,
            onBack: () => context.canPop() ? context.pop() : context.go('/'),
            onShare: _copyShareLink,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGallery(galleryUrls, bannerUrl, branch.name),
                  const SizedBox(height: 16),
                  _buildServicesSection(currency, i18n),
                  if (branch.description?.isNotEmpty == true) ...[
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mô tả',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(stripHtmlTags(branch.description)),
                        ],
                      ),
                    ),
                  ],
                  if (sortedSchedules.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            i18n?.t('shop', 'shop.detail.weeklyScheduleHeading') ??
                                'Giờ mở cửa',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...weeklyDisplayed.map(
                            (s) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(formatWorkScheduleLine(s)),
                            ),
                          ),
                          if (sortedSchedules.length > 1)
                            TextButton(
                              onPressed:
                                  () => setState(
                                    () => _weeklyExpanded = !_weeklyExpanded,
                                  ),
                              child: Text(
                                _weeklyExpanded
                                    ? (i18n?.t(
                                          'shop',
                                          'shop.detail.weeklyScheduleCollapse',
                                        ) ??
                                        'Thu gọn')
                                    : (i18n?.t(
                                          'shop',
                                          'shop.detail.weeklyScheduleViewAll',
                                        ) ??
                                        'Xem tất cả'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _bookAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: _openBooking,
            child: Text(
              i18n?.t('home', 'cta.bookAppointment') ?? 'Đặt lịch hẹn',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGallery(
    List<String> galleryUrls,
    String? bannerUrl,
    String name,
  ) {
    if (galleryUrls.isEmpty && bannerUrl == null) {
      return AspectRatio(
        aspectRatio: 4 / 3,
        child: Container(
          color: AppColors.brandSoft,
          alignment: Alignment.center,
          child: Icon(
            Icons.storefront_outlined,
            size: 48,
            color: AppColors.navy.withValues(alpha: 0.4),
          ),
        ),
      );
    }
    if (galleryUrls.isEmpty) {
      return AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.network(
          bannerUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(color: AppColors.brandSoft),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            controller: _galleryController,
            itemCount: galleryUrls.length,
            onPageChanged: (i) => setState(() => _galleryIndex = i),
            itemBuilder: (context, index) {
              return Image.network(
                galleryUrls[index],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: AppColors.brandSoft),
              );
            },
          ),
          if (galleryUrls.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  galleryUrls.length,
                  (i) => Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          i == _galleryIndex
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServicesSection(NumberFormat currency, AppLocalizations? i18n) {
    if (_serviceGroups.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Text('Chưa có dịch vụ'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            i18n?.t('shop', 'shop.detail.servicesHeading') ?? 'Dịch vụ',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final group in _serviceGroups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              group.groupName,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...group.items.map((item) {
            final price = currency.format(item.basePrice);
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.navy.withValues(alpha: 0.06),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                title: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('$price · ${item.durationMinutes} phút'),
                trailing:
                    item.isOnlineBookable
                        ? IconButton(
                          color: AppColors.brand,
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => _bookSingleService(item),
                        )
                        : null,
                onTap:
                    item.productRouteSlug != null
                        ? () =>
                            context.push('/product/${item.productRouteSlug}')
                        : null,
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _ShopGradientHeader extends StatelessWidget {
  const _ShopGradientHeader({
    required this.branch,
    required this.logoUrl,
    required this.hoursLabel,
    required this.onBack,
    required this.onShare,
  });

  final BranchDetail branch;
  final String? logoUrl;
  final String? hoursLabel;
  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: _tealGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onShare,
                    icon: const Icon(Icons.share_outlined, color: Colors.white),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      backgroundImage:
                          logoUrl != null ? NetworkImage(logoUrl!) : null,
                      child:
                          logoUrl == null
                              ? Text(
                                branch.name.isNotEmpty
                                    ? branch.name.substring(0, 1).toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              )
                              : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            branch.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                          if (branch.address != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              branch.address!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13,
                              ),
                            ),
                          ],
                          if (hoursLabel != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              hoursLabel!,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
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
