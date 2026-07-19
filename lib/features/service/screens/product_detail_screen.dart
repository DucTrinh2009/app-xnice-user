import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/http/api_envelope.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/interact/interact_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/html_text.dart';
import '../../../core/utils/media_url.dart';
import '../../../core/utils/public_key.dart';
import '../../booking/models/onice_book_models.dart';
import '../../booking/providers/booking_session_provider.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../../branch/models/branch_detail_models.dart';
import '../../../core/shell/booking_action_provider.dart';
import 'package:onice_user_app/features/service/lib/resolve_product_share_url.dart';
import '../models/service_info_models.dart';

const _tealGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF84CFA6), Color(0xFF247F70), Color(0xFF1A6356)],
  stops: [0.0, 0.55, 1.0],
);
const _bookAccent = Color(0xFFC64450);

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  ServiceInfoDetail? _service;
  ServicePageContext? _context;
  bool _loading = true;
  String? _error;
  int _tab = 0;
  bool _liked = false;
  bool _viewRecorded = false;

  String _t(String key, [Map<String, Object>? params]) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('shop', 'shop.product.$key', params) ?? key;
  }

  String _tDetail(String key, [Map<String, Object>? params]) {
    final l10n = AppLocalizations.maybeOf(context);
    return l10n?.t('shop', 'shop.detail.$key', params) ?? key;
  }

  @override
  void dispose() {
    // Check mounted before using ref
    if (mounted) {
      if (ref.read(currentBookingActionProvider) == _startBooking) {
        ref.read(currentBookingActionProvider.notifier).state = null;
      }
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final key = tryDecodeServicePublicKey(widget.slug);
    if (key == null) {
      setState(() {
        _loading = false;
        _error = 'Liên kết dịch vụ không hợp lệ';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = await ref.read(serviceApiServiceProvider.future);
      final service = await api.getServiceInfo(
        ServiceInfoLookup.seo(serviceSlug: key.slug, serviceCode: key.code),
      );
      ServicePageContext? pageContext;
      try {
        pageContext = await api.getServicePageContext(
          mappingId: service.mappingId,
        );
      } catch (_) {
        pageContext = null;
      }
      if (mounted) {
        setState(() {
          _service = service;
          _context = pageContext;
          _loading = false;
        });
        ref.read(currentBookingActionProvider.notifier).state = _startBooking;
        _recordViewIfNeeded(service.mappingId);
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error =
              e.statusCode == 404
                  ? 'Không tìm thấy dịch vụ'
                  : 'Không tải được thông tin dịch vụ';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Không tải được thông tin dịch vụ';
        });
      }
    }
  }


  String? get _logoUrl {
    final service = _service;
    if (service == null) return null;
    return resolveMediaUrl(service.avatar) ?? resolveMediaUrl(service.banner);
  }


  Future<void> _recordViewIfNeeded(String mappingId) async {
    if (_viewRecorded) return;
    _viewRecorded = true;
    try {
      final storage = await ref.read(interactLocalStorageProvider.future);
      if (storage.hasRecentViewService(mappingId)) return;
      final api = await ref.read(interactApiServiceProvider.future);
      await api.saveServiceInteract(mappingId: mappingId, view: true);
      storage.rememberViewedService(mappingId);
    } catch (_) {}
  }

  Future<void> _recordLike() async {
    final mappingId = _service?.mappingId;
    if (mappingId == null || _liked) return;
    try {
      final storage = await ref.read(interactLocalStorageProvider.future);
      if (storage.hasLikedService(mappingId)) {
        setState(() => _liked = true);
        return;
      }
      final api = await ref.read(interactApiServiceProvider.future);
      await api.saveServiceInteract(mappingId: mappingId, like: true);
      storage.rememberLikedService(mappingId);
      if (mounted) setState(() => _liked = true);
    } catch (_) {}
  }

  Future<void> _recordShare() async {
    final mappingId = _service?.mappingId;
    if (mappingId == null) return;
    try {
      final api = await ref.read(interactApiServiceProvider.future);
      await api.saveServiceInteract(mappingId: mappingId, share: true);
    } catch (_) {}
  }

  void _copyShareLink() {
    final service = _service;
    if (service == null) return;
    final link = resolveProductShareUrl(service: service, seo: service.seo);
    Clipboard.setData(ClipboardData(text: link));
    unawaited(_recordShare());
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_t('shareSheet.copied'))));
  }

  String? _mapEmbedSrc(ServicePageContextBranch? branch) {
    if (branch == null) return null;
    final lat = branch.latitude;
    final lng = branch.longitude;
    if (lat != null && lng != null && lat.isFinite && lng.isFinite) {
      return 'https://maps.google.com/maps?q=$lat,$lng&z=15&output=embed&hl=vi';
    }
    final addr = branch.address?.trim();
    if (addr != null && addr.isNotEmpty) {
      return 'https://maps.google.com/maps?q=${Uri.encodeComponent(addr)}&z=15&output=embed&hl=vi';
    }
    return null;
  }

  void _startBooking() {
    final service = _service;
    final branch = _context?.branch;
    if (service == null || !service.isOnlineBookable) return;

    final bookBranch =
        branch != null
            ? OniceBookBranch(
              id: branch.id,
              slug: branch.slug,
              code: branch.code,
              displayName: branch.name,
              address: branch.address,
            )
            : null;

    if (bookBranch == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa có thông tin tiệm để đặt lịch')),
      );
      return;
    }

    ref.read(bookingSessionProvider.notifier)
      ..setBranch(bookBranch)
      ..setServices([
        OniceBookServiceLine(
          id: service.id,
          name: service.name,
          price: service.basePrice,
          currency: service.currency,
          durationMinutes: service.durationMinutes,
          groupName: service.groupName,
        ),
      ]);
    context.go('/booking/service');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _service == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? 'Lỗi')),
      );
    }

    final service = _service!;
    final branch = _context?.branch;
    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final price = currency.format(service.basePrice);
    final heroUrl = resolveMediaUrl(service.banner) ?? _logoUrl;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _ProductGradientHeader(
            branch: branch,
            branchLogoUrl: null,
            onBack: () => context.canPop() ? context.pop() : context.go('/'),
            onShare: _copyShareLink,
            onLike: _recordLike,
            liked: _liked,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 88),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHero(service, heroUrl, price),
                  if (branch != null) _buildBranchCard(branch),
                  _buildTabBar(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child:
                        _tab == 0
                            ? _overviewTab(service)
                            : _tab == 1
                            ? _workflowTab()
                            : _tab == 2
                            ? _scheduleTab(branch)
                            : _mapTab(branch),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          service.isOnlineBookable
              ? SafeArea(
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
                    onPressed: _startBooking,
                    child: const Text('Đặt lịch hẹn'),
                  ),
                ),
              )
              : null,
    );
  }

  Widget _buildHero(ServiceInfoDetail service, String? heroUrl, String price) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 120,
              height: 120,
              child:
                  heroUrl != null
                      ? Image.network(heroUrl, fit: BoxFit.cover)
                      : Container(color: AppColors.brandSoft),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (service.groupName != null)
                  Text(
                    service.groupName!,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.brand,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  service.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    height: 1.2,
                  ),
                ),
                if (service.displayCode.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.brand.withValues(alpha: 0.35),
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.brandSoft,
                    ),
                    child: Text(
                      service.displayCode,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.brand,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  '${service.durationMinutes} phút · $price',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  children: [
                    _stat(Icons.event_available_outlined, service.totalBookings),
                    _stat(Icons.visibility_outlined, service.totalViews),
                    _stat(Icons.favorite_border, service.totalLikes),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchCard(ServicePageContextBranch branch) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.navy.withValues(alpha: 0.08)),
      ),
      child: InkWell(
        onTap: () => context.push('/shop/${branch.shopRouteSlug}'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.store_outlined, size: 18, color: AppColors.brand),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    branch.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (branch.address != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        branch.address!,
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.72),
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.navy.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.navy.withValues(alpha: 0.08)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            _tabButton(_t('tabOverview'), 0),
            _tabButton(_t('tabWorkflow'), 1),
            _tabButton(_t('tabSchedule'), 2),
            _tabButton(_t('tabMap'), 3),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _tab == index;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.brand : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color:
                selected
                    ? AppColors.navy
                    : const Color(0x992B333E), // 60% ink
          ),
        ),
      ),
    );
  }

  Widget _stat(IconData icon, int value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.brand),
        const SizedBox(width: 4),
        Text('$value', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _overviewTab(ServiceInfoDetail service) {
    final article = _context?.articleHtml?.trim();
    final catalog = service.description?.trim();
    final raw =
        (article != null && article.isNotEmpty) ? article : catalog;
    final text = stripHtmlTags(raw);
    if (text.isEmpty) {
      return const Text('Chưa có mô tả chi tiết.');
    }
    return Text(text);
  }

  Widget _workflowTab() {
    final workflow = _context?.workflow;
    final steps = [...(workflow?.steps ?? [])]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (steps.isEmpty) {
      return Text(_t('workflowEmpty'));
    }

    final title = workflow?.name?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ),
        if (workflow?.shortDescription != null &&
            workflow!.shortDescription!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(workflow.shortDescription!),
          ),
        ...steps.map((step) {
          final imageUrl = resolveMediaUrl(step.imageUrl);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.navy.withValues(alpha: 0.08)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.brandSoft,
                    child: Text(
                      '${step.sortOrder}',
                      style: const TextStyle(
                        color: AppColors.brand,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (step.description != null &&
                            step.description!.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(step.description!),
                          ),
                      ],
                    ),
                  ),
                  if (imageUrl != null) ...[
                    const SizedBox(width: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        imageUrl,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _mapTab(ServicePageContextBranch? branch) {
    final embedSrc = _mapEmbedSrc(branch);
    if (embedSrc == null) {
      return const Text('Chưa có thông tin bản đồ.');
    }
    return _MapEmbedView(
      embedSrc: embedSrc,
      address: branch?.address,
      iframeTitle: _tDetail('mapIframeTitle', {'name': branch?.name ?? ''}),
    );
  }

  Widget _scheduleTab(ServicePageContextBranch? branch) {
    final schedules = branch?.workSchedules ?? [];
    if (schedules.isEmpty) {
      return const Text('Chưa có lịch hoạt động.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          schedules.map((s) {
            final label = kWeekdayLabels[s.dayOfWeek.clamp(1, 7)];
            final line =
                s.isClosed
                    ? '$label: Nghỉ'
                    : '$label: ${s.openTime ?? '--:--'} – ${s.closeTime ?? '--:--'}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(line),
            );
          }).toList(),
    );
  }
}

class _ProductGradientHeader extends StatelessWidget {
  const _ProductGradientHeader({
    required this.branch,
    required this.branchLogoUrl,
    required this.onBack,
    required this.onShare,
    required this.onLike,
    required this.liked,
  });

  final ServicePageContextBranch? branch;
  final String? branchLogoUrl;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onLike;
  final bool liked;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: _tealGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onLike,
                    icon: Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      color: liked ? Colors.redAccent : Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: onShare,
                    icon: const Icon(Icons.share_outlined, color: Colors.white),
                  ),
                ],
              ),
              if (branch != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white.withValues(alpha: 0.15),
                        backgroundImage:
                            branchLogoUrl != null
                                ? NetworkImage(branchLogoUrl!)
                                : null,
                        child:
                            branchLogoUrl == null
                                ? Text(
                                  branch!.name.substring(0, 1).toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              branch!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            if (branch!.address != null)
                              Text(
                                branch!.address!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                ),
                              ),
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

class _MapEmbedView extends StatefulWidget {
  const _MapEmbedView({
    required this.embedSrc,
    this.address,
    required this.iframeTitle,
  });

  final String embedSrc;
  final String? address;
  final String iframeTitle;

  @override
  State<_MapEmbedView> createState() => _MapEmbedViewState();
}

class _MapEmbedViewState extends State<_MapEmbedView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(Uri.parse(widget.embedSrc));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 240,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: WebViewWidget(controller: _controller),
          ),
        ),
        if (widget.address != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.address!,
            style: TextStyle(color: AppColors.magenta.withValues(alpha: 0.9)),
          ),
        ],
      ],
    );
  }
}
