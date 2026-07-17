import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/media_url.dart';
import '../models/home_section_models.dart';

/// View-model tường minh của ServiceCard (Hồ sơ dự án §8.5: cấm `dynamic`).
/// Web gốc: home-service-product-grid-section.tsx:95-146 + home-service-card-image-overlay.tsx.
class ServiceCardData {
  const ServiceCardData({
    required this.name,
    this.imageUrl,
    this.locationLine,
    this.likesCount = 0,
    this.bookingsCount = 0,
    required this.durationMinutes,
    required this.basePrice,
    required this.routePath,
  });

  factory ServiceCardData.fromHomeItem(HomeServiceItem item) {
    final address = item.branchAddress?.trim();
    return ServiceCardData(
      name: item.serviceName,
      imageUrl:
          item.serviceBanner ??
          item.branchBanner ??
          item.serviceAvatar ??
          item.branchAvatar,
      locationLine: [
        item.branchName,
        if (address != null && address.isNotEmpty) address,
      ].join(' · '),
      likesCount: item.totalViews,
      bookingsCount: item.totalBookings,
      durationMinutes: item.durationMinutes,
      basePrice: item.basePrice,
      routePath: '/product/${item.productRouteSlug}',
    );
  }

  final String name;
  final String? imageUrl;
  final String? locationLine;
  final int likesCount;
  final int bookingsCount;
  final int durationMinutes;
  final int basePrice;
  final String routePath;
}

class HomeServiceCard extends StatelessWidget {
  const HomeServiceCard({super.key, required this.data, this.onTap});

  final ServiceCardData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    ).format(data.basePrice);
    final image = resolveMediaUrl(data.imageUrl);
    void open() => onTap != null ? onTap!() : context.push(data.routePath);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        // web: viền #E8ECEF 80%
        border: Border.all(color: const Color(0xCCE8ECEF)),
        // web: shadow 0 8 28 rgba(43,51,62,0.08)
        boxShadow: const [
          BoxShadow(
            color: Color(0x142B333E),
            offset: Offset(0, 8),
            blurRadius: 28,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: GestureDetector(
              onTap: open,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image != null)
                    Image.network(image, fit: BoxFit.cover)
                  else
                    Container(
                      color: AppColors.brandSoft,
                      child: const Icon(
                        Icons.spa_outlined,
                        color: AppColors.brand,
                      ),
                    ),
                  // web: gradient 180deg ink 4% -> 18%@55% -> 42%
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, 0.55, 1],
                          colors: [
                            Color(0x0A2B333E),
                            Color(0x2E2B333E),
                            Color(0x6B2B333E),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (data.likesCount > 0 || data.bookingsCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _ServiceStatsPill(
                        likesCount: data.likesCount,
                        bookingsCount: data.bookingsCount,
                      ),
                    ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _ServiceImageInfoPanel(
                      title: data.name,
                      addressLine: data.locationLine,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${data.durationMinutes} phút',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brand,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 32,
                  child: FilledButton(
                    onPressed: open,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Đặt lịch hẹn'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceStatsPill extends StatelessWidget {
  const _ServiceStatsPill({
    required this.likesCount,
    required this.bookingsCount,
  });

  final int likesCount;
  final int bookingsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        // web: nền #2B333E/80
        color: const Color(0xCC2B333E),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite, size: 12, color: Color(0xFFF6816F)),
          const SizedBox(width: 4),
          Text(
            '$likesCount yêu thích · $bookingsCount lượt book',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceImageInfoPanel extends StatelessWidget {
  const _ServiceImageInfoPanel({required this.title, this.addressLine});

  final String title;
  final String? addressLine;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        // web: nền #2B333E/52, border-top white/12
        color: Color(0x852B333E),
        border: Border(top: BorderSide(color: Color(0x1FFFFFFF))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: Colors.white,
            ),
          ),
          if (addressLine != null && addressLine!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.place_outlined,
                    size: 14,
                    color: Color(0xE6FFFFFF),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    addressLine!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: Color(0xE6FFFFFF),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// View-model tường minh của StaffCard (web: home-staff-carousel-section.tsx:50-118).
class StaffCardData {
  const StaffCardData({
    required this.name,
    required this.code,
    this.imageUrl,
    this.roleLabel = 'Chuyên viên',
    required this.branchName,
    this.branchAddress,
    required this.routePath,
  });

  factory StaffCardData.fromHomeItem(HomeStaffItem item) {
    final role = item.roleTitle?.trim();
    return StaffCardData(
      name: item.name,
      code: item.code,
      imageUrl: item.avatar ?? item.branchBanner,
      roleLabel: role != null && role.isNotEmpty ? role : 'Chuyên viên',
      branchName: item.branchName,
      branchAddress: item.branchAddress,
      routePath: item.shopAppointmentRoute,
    );
  }

  final String name;
  final String code;
  final String? imageUrl;
  final String roleLabel;
  final String branchName;
  final String? branchAddress;
  final String routePath;
}

class HomeStaffCard extends StatelessWidget {
  const HomeStaffCard({
    super.key,
    required this.data,
    this.onTap,
    this.compact = false,
  });

  final StaffCardData data;
  final VoidCallback? onTap;
  final bool compact;

  void _open(BuildContext context) =>
      onTap != null ? onTap!() : context.push(data.routePath);

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _StaffListCard(data: data, onOpen: () => _open(context));
    }
    return SizedBox(
      width: 220,
      child: _StaffFeaturedCard(data: data, onOpen: () => _open(context)),
    );
  }
}

class _StaffFeaturedCard extends StatelessWidget {
  const _StaffFeaturedCard({required this.data, required this.onOpen});

  final StaffCardData data;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final image = resolveMediaUrl(data.imageUrl);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xCCE8ECEF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A2B333E),
            offset: Offset(0, 8),
            blurRadius: 28,
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image != null)
              Image.network(image, fit: BoxFit.cover, alignment: Alignment.topCenter)
            else
              Container(
                color: AppColors.brandSoft,
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.brand,
                  size: 48,
                ),
              ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x002B333E), Color(0x0F2B333E)],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _StaffInfoOverlay(data: data, onOpen: onOpen),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffListCard extends StatelessWidget {
  const _StaffListCard({required this.data, required this.onOpen});

  final StaffCardData data;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final image = resolveMediaUrl(data.imageUrl);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        clipBehavior: Clip.antiAlias,
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onOpen,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xCCE8ECEF)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: SizedBox(
              height: 108,
              child: Row(
                children: [
                  SizedBox(
                    width: 86,
                    child:
                        image != null
                            ? Image.network(
                              image,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            )
                            : Container(
                              color: AppColors.brandSoft,
                              child: const Icon(
                                Icons.person_outline_rounded,
                                color: AppColors.brand,
                              ),
                            ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${data.code} · ${data.branchName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _StaffBookButton(onPressed: onOpen, compact: true),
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
      ),
    );
  }
}

class _StaffInfoOverlay extends StatelessWidget {
  const _StaffInfoOverlay({required this.data, required this.onOpen});

  final StaffCardData data;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.18, 0.45, 0.72, 1],
              colors: [
                Color(0x002B333E),
                Color(0x0F2B333E),
                Color(0x472B333E),
                Color(0x9E2B333E),
                Color(0xE02B333E),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                _StaffRoleBadge(label: data.roleLabel),
                const SizedBox(height: 12),
                _StaffMetaRow(icon: Icons.badge_outlined, label: data.code),
                const SizedBox(height: 8),
                _StaffMetaRow(icon: Icons.storefront_outlined, label: data.branchName),
                if (data.branchAddress != null &&
                    data.branchAddress!.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _StaffMetaRow(
                    icon: Icons.place_outlined,
                    label: data.branchAddress!,
                    maxLines: 2,
                  ),
                ],
              ],
            ),
          ),
        ),
        _StaffBookButton(onPressed: onOpen),
      ],
    );
  }
}

class _StaffRoleBadge extends StatelessWidget {
  const _StaffRoleBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF07B7B), Color(0xFFE85D75)],
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 12, color: Colors.white),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffMetaRow extends StatelessWidget {
  const _StaffMetaRow({
    required this.icon,
    required this.label,
    this.maxLines = 1,
  });

  final IconData icon;
  final String label;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: const Color(0xBFFFFFFF)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xEBFFFFFF),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

class _StaffBookButton extends StatelessWidget {
  const _StaffBookButton({required this.onPressed, this.compact = false});

  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return SizedBox(
        height: 32,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          child: const Text('Đặt lịch hẹn'),
        ),
      );
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE85D75), Color(0xFFF07B7B), Color(0xFFF4A261)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.white),
                const Expanded(
                  child: Text(
                    'Đặt lịch hẹn',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.accent,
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

/// View-model tường minh của BrandCard (web: home-brand-carousel-section.tsx:41-98).
class BrandCardData {
  const BrandCardData({
    required this.displayName,
    this.bannerUrl,
    this.avatarUrl,
    this.address,
    required this.likesCount,
    required this.bookingsCount,
    required this.routePath,
  });

  factory BrandCardData.fromHomeItem(HomeBrandItem item) {
    return BrandCardData(
      displayName: item.displayName,
      bannerUrl: item.banner ?? item.avatar,
      avatarUrl: item.avatar,
      address: item.address,
      likesCount: item.totalLikeCount,
      bookingsCount: item.totalBookingCount,
      routePath: '/shop/${item.shopRouteSlug}',
    );
  }

  final String displayName;
  final String? bannerUrl;
  final String? avatarUrl;
  final String? address;
  final int likesCount;
  final int bookingsCount;
  final String routePath;
}

class HomeBrandCard extends StatelessWidget {
  const HomeBrandCard({super.key, required this.data, this.onTap});

  final BrandCardData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final banner = resolveMediaUrl(data.bannerUrl);
    final avatar = resolveMediaUrl(data.avatarUrl);
    void open() => onTap != null ? onTap!() : context.push(data.routePath);
    return SizedBox(
      width: 282,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xCCE8ECEF)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x142B333E),
              offset: Offset(0, 8),
              blurRadius: 28,
            ),
          ],
        ),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: InkWell(
            onTap: open,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (banner != null)
                  Image.network(banner, fit: BoxFit.cover)
                else
                  Container(color: AppColors.brandSoft),
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, 0.42, 1],
                        colors: [
                          Color(0x1F2B333E),
                          Color(0x472B333E),
                          Color(0xE02B333E),
                        ],
                      ),
                    ),
                  ),
                ),
                if (data.likesCount > 0 || data.bookingsCount > 0)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _BrandStatsPill(
                      likesCount: data.likesCount,
                      bookingsCount: data.bookingsCount,
                    ),
                  ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (avatar != null)
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.surface,
                          backgroundImage: NetworkImage(avatar),
                        )
                      else
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.brandSoft,
                          child: const Icon(
                            Icons.storefront_outlined,
                            size: 20,
                            color: AppColors.brand,
                          ),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              data.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              data.address?.trim().isNotEmpty == true
                                  ? data.address!
                                  : 'Salon nổi bật',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xE6FFFFFF),
                                fontSize: 12,
                                height: 1.35,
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
      ),
    );
  }
}

class _BrandStatsPill extends StatelessWidget {
  const _BrandStatsPill({
    required this.likesCount,
    required this.bookingsCount,
  });

  final int likesCount;
  final int bookingsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xCC2B333E),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite, size: 12, color: Color(0xFFF6816F)),
          const SizedBox(width: 4),
          Text(
            '$likesCount yêu thích · $bookingsCount lượt book',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
