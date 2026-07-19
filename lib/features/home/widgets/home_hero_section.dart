import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xnice/xnice_brand_logo.dart';
import '../../../core/widgets/xnice/xnice_toast.dart';

class HomeHeroSection extends StatelessWidget {
  const HomeHeroSection({
    super.key,
    required this.city,
    required this.onCityTap,
    required this.onSearchTap,
  });

  final String city;
  final VoidCallback onCityTap;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/brand/background-home.png'),
          fit: BoxFit.cover,
          alignment: Alignment(-0.4, 1.0),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.of(context).padding.top + 12,
          16,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const XNiceBrandLogo(height: 24),
                const Spacer(),
                Material(
                  color: Colors.white.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: onCityTap,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: AppColors.coral,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            city,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _HeroTitleLine(
              prefix: 'Tìm đúng ',
              highlight: 'Dịch vụ',
              highlightColor: AppColors.coral,
            ),
            const SizedBox(height: 4),
            _HeroTitleLine(
              prefix: 'Chọn đúng ',
              highlight: 'Chuyên viên',
              highlightColor: AppColors.brand,
            ),
            const SizedBox(height: 4),
            _HeroTitleLine(
              prefix: 'Đặt đúng ',
              highlight: 'Lịch',
              highlightColor: AppColors.primary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Khám phá và đặt lịch chăm sóc diện mạo, cơ thể và thư giãn. Biết rõ Dịch vụ, Chuyên viên, Địa điểm và khung giờ trước khi tạo Lịch hẹn.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
                height: 1.35,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Bạn muốn chăm sóc điều gì?',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _SearchCard(onSearchTap: onSearchTap, onCityTap: onCityTap),
            const SizedBox(height: 20),
            _TopLinksStrip(
              onServiceTap: () => context.push('/service'),
              onStaffTap: () => context.push('/search'),
              onLocationTap: onCityTap,
              onBookingTap: () => context.push('/appointments'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroTitleLine extends StatelessWidget {
  const _HeroTitleLine({
    required this.prefix,
    required this.highlight,
    required this.highlightColor,
  });

  final String prefix;
  final String highlight;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    const baseStyle = TextStyle(
      color: AppColors.ink,
      fontSize: 30,
      height: 1.25,
      fontWeight: FontWeight.w600,
    );
    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 24,
                color: highlightColor,
              ),
            ),
          ),
          TextSpan(text: prefix),
          TextSpan(text: highlight, style: TextStyle(color: highlightColor)),
        ],
      ),
    );
  }
}

class _SearchCard extends StatelessWidget {
  const _SearchCard({required this.onSearchTap, required this.onCityTap});

  final VoidCallback onSearchTap;
  final VoidCallback onCityTap;

  @override
  Widget build(BuildContext context) {
    return Container(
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
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          _SearchField(
            icon: Icons.search_rounded,
            placeholder: 'Tìm chuyên viên, dịch vụ hoặc địa điểm',
            onTap: onSearchTap,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 7,
                child: _SearchField(
                  icon: Icons.place_outlined,
                  placeholder: 'Ở đâu?',
                  onTap: onCityTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: _SearchField(
                  icon: Icons.access_time_rounded,
                  placeholder: _todayLabel(),
                  onTap: () => showXNiceToast(context, 'Tính năng đang được phát triển'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _todayLabel() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(now.day)}/${two(now.month)}/${now.year}';
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.icon,
    required this.placeholder,
    required this.onTap,
  });

  final IconData icon;
  final String placeholder;
  final VoidCallback onTap;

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
            border: Border.all(color: const Color(0xFFE8ECEF)),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  placeholder,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopLinksStrip extends StatelessWidget {
  const _TopLinksStrip({
    required this.onServiceTap,
    required this.onStaffTap,
    required this.onLocationTap,
    required this.onBookingTap,
  });

  final VoidCallback onServiceTap;
  final VoidCallback onStaffTap;
  final VoidCallback onLocationTap;
  final VoidCallback onBookingTap;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.spa_outlined, 'Dịch vụ', const Color(0xFF7B5BB8), onServiceTap),
      (Icons.person_outline, 'Chuyên viên', AppColors.ink, onStaffTap),
      (Icons.place_outlined, 'Địa điểm', AppColors.brand, onLocationTap),
      (
        Icons.calendar_month_outlined,
        'Lịch hẹn',
        AppColors.coral,
        onBookingTap,
      ),
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return Material(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: item.$4,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                constraints: const BoxConstraints(minWidth: 88),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x142B333E),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.$1, size: 16, color: item.$3),
                    const SizedBox(width: 6),
                    Text(
                      item.$2,
                      style: TextStyle(
                        color: item.$3,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
