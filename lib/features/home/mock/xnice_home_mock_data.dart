import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/home_section_models.dart';

class XNiceHomeMockData {
  static const city = 'Hà Nội';

  static const upcoming = XNiceUpcoming(
    weekday: 'Thứ Bảy',
    dayNumber: '04',
    kicker: 'Lịch hẹn sắp tới',
    title: 'Gội đầu dưỡng sinh',
    meta: '10:30 · Mai Phạm · Mộc Nhiên Head Spa',
  );

  static const eventBanners = [
    HomeEventBannerItem(
      id: 'event-1',
      title: 'Tuần lễ làm đẹp rực rỡ',
      description: 'Ưu đãi chọn lọc cho móng, mi và chăm sóc da đầu',
      imageUrl:
          'https://images.unsplash.com/photo-1522337634332-79654d3c9d88?auto=format&fit=crop&w=1200&q=80',
      ctaLabel: 'Khám phá',
      ctaRoute: '/shop',
    ),
    HomeEventBannerItem(
      id: 'event-2',
      title: 'Chạm vào mùa ưu đãi spa',
      description: 'Khung giờ vàng cho massage, phục hồi và thư giãn',
      imageUrl:
          'https://images.unsplash.com/photo-1515377905703-c4788e51af15?auto=format&fit=crop&w=1200&q=80',
      ctaLabel: 'Khám phá',
      ctaRoute: '/shop',
    ),
    HomeEventBannerItem(
      id: 'event-3',
      title: 'Salon gần bạn đang mở lịch',
      description: 'Đặt nhanh với các salon nổi bật quanh khu vực của bạn',
      imageUrl:
          'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?auto=format&fit=crop&w=1200&q=80',
      ctaLabel: 'Khám phá',
      ctaRoute: '/shop',
    ),
  ];

  static const quickChips = [
    'Tất cả',
    'Có lịch hôm nay',
    'Sau 18:00',
    'Gần tôi',
    'Chọn Chuyên viên',
  ];

  static const categories = [
    XNiceCategory(
      label: 'Làm móng',
      description: 'Sơn gel, chăm sóc móng',
      icon: Icons.back_hand_outlined,
      color: AppColors.brand,
      softColor: AppColors.brandSoft,
    ),
    XNiceCategory(
      label: 'Nối mi',
      description: 'Nối, uốn và chăm sóc mi',
      icon: Icons.visibility_outlined,
      color: AppColors.coral,
      softColor: AppColors.coralSoft,
    ),
    XNiceCategory(
      label: 'Chân mày',
      description: 'Tạo dáng và chăm sóc',
      icon: Icons.edit_outlined,
      color: AppColors.brand,
      softColor: AppColors.brandSoft,
    ),
    XNiceCategory(
      label: 'Tóc & da đầu',
      description: 'Nhuộm, phục hồi, chăm sóc',
      icon: Icons.content_cut_outlined,
      color: AppColors.coral,
      softColor: AppColors.coralSoft,
    ),
    XNiceCategory(
      label: 'Gội dưỡng sinh',
      description: 'Thư giãn và phục hồi da đầu',
      icon: Icons.spa_outlined,
      color: AppColors.brand,
      softColor: AppColors.brandSoft,
    ),
  ];

  static const availabilitySlots = ['18:30', '19:45', '20:30', '+'];

  static const services = [
    XNiceAvailabilityCard(
      id: 'service-1',
      imageUrl:
          'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?auto=format&fit=crop&w=800&q=80',
      badge: 'Có lịch hôm nay',
      title: 'Massage cổ-vai-gáy thư giãn',
      meta: 'Linh Trần · Mộc Nhiên Head Spa',
      trust: '4.9 ★ · 142 đánh giá',
      conditions: '60 phút · 390.000đ',
      ctaLabel: 'Chọn lịch',
    ),
    XNiceAvailabilityCard(
      id: 'service-2',
      imageUrl:
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=800&q=80',
      badge: 'Có lịch hôm nay',
      title: 'Gội đầu dưỡng sinh',
      meta: 'Mai Phạm · An Nhiên Wellness',
      trust: '4.8 ★ · 96 đánh giá',
      conditions: '75 phút · 320.000đ',
      ctaLabel: 'Chọn lịch',
    ),
  ];

  static const specialists = [
    XNiceAvailabilityCard(
      id: 'specialist-1',
      imageUrl:
          'https://images.unsplash.com/photo-1594824475317-87ea7d7d2f44?auto=format&fit=crop&w=800&q=80',
      badge: 'Có lịch 19:45',
      title: 'Linh Trần',
      meta: 'Massage · Gội dưỡng sinh',
      trust: '4.9 ★ · 212 khách',
      conditions: 'Mộc Nhiên Head Spa',
      ctaLabel: 'Xem lịch',
    ),
    XNiceAvailabilityCard(
      id: 'specialist-2',
      imageUrl:
          'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?auto=format&fit=crop&w=800&q=80',
      badge: 'Có lịch 20:30',
      title: 'Mai Phạm',
      meta: 'Gội dưỡng sinh · Trị liệu da đầu',
      trust: '4.8 ★ · 176 khách',
      conditions: 'An Nhiên Wellness',
      ctaLabel: 'Xem lịch',
    ),
    XNiceAvailabilityCard(
      id: 'specialist-3',
      imageUrl:
          'https://images.unsplash.com/photo-1614283233556-f35b0c801ef1?auto=format&fit=crop&w=800&q=80',
      badge: 'Có lịch 18:30',
      title: 'Hà Nguyễn',
      meta: 'Làm móng · Nối mi',
      trust: '4.7 ★ · 91 khách',
      conditions: 'Luna Beauty',
      ctaLabel: 'Xem lịch',
    ),
  ];

  static const pros = [
    XNicePro(
      name: 'Linh Trần',
      specialty: 'Massage · Gội',
      availability: 'Có lịch 19:45 hôm nay',
    ),
    XNicePro(
      name: 'Mai Phạm',
      specialty: 'Gội dưỡng sinh',
      availability: 'Có lịch 20:30 hôm nay',
    ),
    XNicePro(
      name: 'Hà Nguyễn',
      specialty: 'Nối mi · Chân mày',
      availability: 'Có lịch 18:30 hôm nay',
    ),
  ];

  static const rebook = XNiceRebook(
    title: 'Gội đầu dưỡng sinh',
    meta: 'Mai Phạm · Lần gần nhất: 5 tuần trước',
    button: 'Xem lịch trống',
  );

  static const places = [
    XNicePlace(
      name: 'Mộc Nhiên Head Spa',
      meta: '1.2km · Gội dưỡng sinh',
      imageUrl:
          'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?auto=format&fit=crop&w=800&q=80',
    ),
    XNicePlace(
      name: 'An Nhiên Wellness',
      meta: '2.4km · Massage thư giãn',
      imageUrl:
          'https://images.unsplash.com/photo-1556228578-8c89e6adf883?auto=format&fit=crop&w=800&q=80',
    ),
  ];

  static const guide = XNiceGuide(
    kicker: 'Mẹo đặt lịch',
    title: '3 khung giờ dễ đặt lịch nhanh sau giờ làm',
    action: 'Đọc nhanh →',
    imageUrl:
        'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?auto=format&fit=crop&w=400&q=80',
  );
}

class XNiceUpcoming {
  const XNiceUpcoming({
    required this.weekday,
    required this.dayNumber,
    required this.kicker,
    required this.title,
    required this.meta,
  });

  final String weekday;
  final String dayNumber;
  final String kicker;
  final String title;
  final String meta;
}

class XNiceCategory {
  const XNiceCategory({
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    required this.softColor,
  });

  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final Color softColor;
}

class XNiceAvailabilityCard {
  const XNiceAvailabilityCard({
    required this.id,
    required this.imageUrl,
    required this.badge,
    required this.title,
    required this.meta,
    required this.trust,
    required this.conditions,
    required this.ctaLabel,
  });

  final String id;
  final String imageUrl;
  final String badge;
  final String title;
  final String meta;
  final String trust;
  final String conditions;
  final String ctaLabel;
}

class XNicePro {
  const XNicePro({
    required this.name,
    required this.specialty,
    required this.availability,
  });

  final String name;
  final String specialty;
  final String availability;
}

class XNiceRebook {
  const XNiceRebook({
    required this.title,
    required this.meta,
    required this.button,
  });

  final String title;
  final String meta;
  final String button;
}

class XNicePlace {
  const XNicePlace({
    required this.name,
    required this.meta,
    required this.imageUrl,
  });

  final String name;
  final String meta;
  final String imageUrl;
}

class XNiceGuide {
  const XNiceGuide({
    required this.kicker,
    required this.title,
    required this.action,
    required this.imageUrl,
  });

  final String kicker;
  final String title;
  final String action;
  final String imageUrl;
}
