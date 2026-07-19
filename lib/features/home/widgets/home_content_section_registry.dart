import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/home_content_blocks_fallback.dart';
import '../models/home_content_block_models.dart';
import '../providers/home_providers.dart';
import 'home_business_promo_section.dart';
import 'home_customer_reviews_carousel_section.dart';
import 'home_marketplace_sections.dart';
import 'home_recently_viewed_section.dart';

class HomeSectionActions {
  const HomeSectionActions({
    required this.onServiceTap,
    required this.onDateTap,
    required this.onTimeTap,
    required this.onStaffTap,
    required this.onSubmit,
    required this.quickKeywords,
  });

  final VoidCallback onServiceTap;
  final VoidCallback onDateTap;
  final VoidCallback onTimeTap;
  final VoidCallback onStaffTap;
  final VoidCallback onSubmit;
  final List<String>? quickKeywords;
}

/// sectionType chưa có widget App → ẩn (mirror web HOME_CLIENT_SHELL_SECTION_TYPES).
const homeUnsupportedSectionTypes = <String>{
  'promoHeading',
  'collectionFeaturedGrid',
  'eventSpotlight',
  'servicePromoCarousel',
};

List<String> collectHiddenHomeSectionTypes(List<HomeContentBlock> rawBlocks) {
  final hidden = <String>{};
  for (final block in rawBlocks) {
    if (!block.isActive || !block.isView) {
      hidden.add('${block.sectionType} (isView/isActive)');
      continue;
    }
    if (!homeClientShellSectionTypes.contains(block.sectionType)) {
      hidden.add(block.sectionType);
    }
  }
  return hidden.toList()..sort();
}

Widget? buildHomeContentSection({
  required HomeContentBlock block,
  required WidgetRef ref,
  required HomeSectionActions actions,
}) {
  switch (block.sectionType) {
    case 'eventHeroCarousel':
      return HomeEventHeroSection(
        items: ref.watch(homeEventBannerProvider).valueOrNull ?? const [],
      );
    case 'scheduleFinder':
      return HomeScheduleFinderSection(
        onServiceTap: actions.onServiceTap,
        onDateTap: actions.onDateTap,
        onTimeTap: actions.onTimeTap,
        onStaffTap: actions.onStaffTap,
        onSubmit: actions.onSubmit,
      );
    case 'serviceCategoryCarousel':
      return const HomeCategoryGridSection();
    case 'serviceProductGrid':
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: HomeServiceGridSection(
          items: ref.watch(homeServiceGridProvider).valueOrNull ?? const [],
        ),
      );
    case 'staffCarousel':
      return HomeStaffCarouselSection(
        items: ref.watch(homeStaffCarouselProvider).valueOrNull ?? const [],
      );
    case 'brandCarousel':
      return HomeBrandCarouselSection(
        items: ref.watch(homeBrandCarouselProvider).valueOrNull ?? const [],
      );
    case 'postListGrid':
      return HomePostListSection(
        items: ref.watch(homeBlogPostsProvider).valueOrNull ?? const [],
      );
    case 'customerReviews':
      return const HomeCustomerReviewsCarouselSection();
    default:
      return null;
  }
}

List<Widget> buildHomeTailSections() {
  return const [
    HomeRecentlyViewedSection(),
    HomeCustomerReviewsCarouselSection(),
    HomeBusinessPromoSection(),
  ];
}

List<Widget> buildHomeContentSections({
  required List<HomeContentBlock> blocks,
  required WidgetRef ref,
  required HomeSectionActions actions,
}) {
  final widgets = <Widget>[];
  var hasPostListGrid = false;

  for (final block in blocks) {
    final section = buildHomeContentSection(
      block: block,
      ref: ref,
      actions: actions,
    );
    if (section == null) continue;

    if (block.sectionType == 'postListGrid') {
      hasPostListGrid = true;
      widgets.add(section);
      widgets.addAll(buildHomeTailSections());
      continue;
    }

    widgets.add(section);
  }

  if (!hasPostListGrid) {
    widgets.addAll(buildHomeTailSections());
  }

  return widgets;
}
