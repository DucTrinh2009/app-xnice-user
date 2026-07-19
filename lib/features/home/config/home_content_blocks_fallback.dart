import '../models/home_content_block_models.dart';

/// Snapshot thứ tự Home hiện tại — dùng khi API lỗi/rỗng (mirror web fallback).
const homeContentBlocksFallback = <HomeContentBlock>[
  HomeContentBlock(
    id: 'schedule-finder',
    sectionKey: 'schedule_finder',
    order: 15,
    sectionType: 'scheduleFinder',
    isActive: true,
    isView: true,
    maxItems: 1,
    contentSource: HomeContentSource(kind: 'static', ref: 'HOME_SCHEDULE_FINDER_DEFAULTS'),
  ),
  HomeContentBlock(
    id: 'events-hero',
    sectionKey: 'event_hero_carousel',
    order: 16,
    sectionType: 'eventHeroCarousel',
    isActive: true,
    isView: true,
    maxItems: 3,
    contentSource: HomeContentSource(kind: 'static', ref: 'eventBanners'),
  ),
  HomeContentBlock(
    id: 'service-categories',
    sectionKey: 'service_category_carousel',
    order: 20,
    sectionType: 'serviceCategoryCarousel',
    isActive: true,
    isView: true,
    maxItems: 12,
    contentSource: HomeContentSource(kind: 'static', ref: 'MOCK_SERVICE_CATEGORY_ITEMS'),
  ),
  HomeContentBlock(
    id: 'services-grid',
    sectionKey: 'service_experience',
    order: 30,
    sectionType: 'serviceProductGrid',
    isActive: true,
    isView: true,
    maxItems: 6,
    contentSource: HomeContentSource(kind: 'static', ref: 'MOCK_SHOP_SERVICES'),
  ),
  HomeContentBlock(
    id: 'staff-carousel',
    sectionKey: 'staff_carousel',
    order: 40,
    sectionType: 'staffCarousel',
    isActive: true,
    isView: true,
    maxItems: 10,
    contentSource: HomeContentSource(kind: 'static', ref: 'MOCK_BRAND_STAFF'),
  ),
  HomeContentBlock(
    id: 'brands-featured',
    sectionKey: 'brand_carousel',
    order: 45,
    sectionType: 'brandCarousel',
    isActive: true,
    isView: true,
    maxItems: 10,
    contentSource: HomeContentSource(kind: 'static', ref: 'HOME_BRAND_SLIDES'),
  ),
  HomeContentBlock(
    id: 'posts-latest',
    sectionKey: 'post_list_grid',
    order: 60,
    sectionType: 'postListGrid',
    isActive: true,
    isView: true,
    maxItems: 4,
    contentSource: HomeContentSource(kind: 'static', ref: 'MOCK_SHOP_POSTS'),
  ),
  HomeContentBlock(
    id: 'reviews-latest',
    sectionKey: 'customer_reviews',
    order: 70,
    sectionType: 'customerReviews',
    isActive: true,
    isView: true,
    maxItems: 4,
    contentSource: HomeContentSource(kind: 'static', ref: 'HOME_CUSTOMER_REVIEWS'),
  ),
];

List<HomeContentBlock> resolveHomeShellContentBlocks(
  List<HomeContentBlock> blocks,
) {
  return [...blocks]
      .where((block) => block.isActive && block.isView)
      .where((block) => homeClientShellSectionTypes.contains(block.sectionType))
      .toList()
    ..sort((a, b) => a.order.compareTo(b.order));
}

const homeClientShellSectionTypes = <String>{
  'eventHeroCarousel',
  'scheduleFinder',
  'serviceCategoryCarousel',
  'serviceProductGrid',
  'staffCarousel',
  'brandCarousel',
  'postListGrid',
  'customerReviews',
};
