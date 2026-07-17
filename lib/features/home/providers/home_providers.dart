import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_dependencies.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../../service/models/service_group_models.dart';
import '../mock/xnice_home_mock_data.dart';
import '../config/home_content_blocks_fallback.dart';
import '../models/home_content_block_models.dart';
import '../models/home_section_models.dart';
import '../services/home_api_service.dart';

final homeApiServiceProvider = FutureProvider<HomeApiService>((ref) async {
  final client = await ref.watch(apiClientProvider.future);
  return HomeApiService(client.dio);
});


final homeContentBlocksProvider =
    FutureProvider.autoDispose<List<HomeContentBlock>>((ref) async {
      try {
        final api = await ref.watch(homeApiServiceProvider.future);
        final result = await api.getContentBlocks();
        final shell = resolveHomeShellContentBlocks(result.blocks);
        return shell.isEmpty ? homeContentBlocksFallback : shell;
      } catch (_) {
        return homeContentBlocksFallback;
      }
    });

final homeBrandCarouselProvider =
    FutureProvider.autoDispose<List<HomeBrandItem>>((ref) async {
      final api = await ref.watch(homeApiServiceProvider.future);
      return api.getBrandCarouselItems();
    });

final homeEventBannerProvider =
    FutureProvider.autoDispose<List<HomeEventBannerItem>>((ref) async {
      return XNiceHomeMockData.eventBanners;
    });

final homeServiceGridProvider =
    FutureProvider.autoDispose<List<HomeServiceItem>>((ref) async {
      final api = await ref.watch(homeApiServiceProvider.future);
      return api.getServiceExperienceItems();
    });

final homeStaffCarouselProvider =
    FutureProvider.autoDispose<List<HomeStaffItem>>((ref) async {
      final api = await ref.watch(homeApiServiceProvider.future);
      return api.getStaffCarouselItems();
    });

final homeBlogPostsProvider =
    FutureProvider.autoDispose<List<HomePostItem>>((ref) async {
      final api = await ref.watch(homeApiServiceProvider.future);
      return api.getBlogHomePosts();
    });

final heroServiceGroupListProvider =
    FutureProvider.autoDispose<List<ServiceGroupListItem>>((ref) async {
      final api = await ref.watch(serviceApiServiceProvider.future);
      return api.listServiceGroups();
    });

final searchSheetQuickKeywordsProvider =
    FutureProvider.autoDispose<List<String>>((ref) async {
      const fallback = [
        'Massage',
        'Gội dưỡng sinh',
        'Làm móng',
        'Nối mi',
        'Tóc & da đầu',
      ];
      try {
        final api = await ref.watch(searchApiServiceProvider.future);
        final result = await api.getSuggestions('');
        final source =
            result.trends.isNotEmpty
                ? result.trends.map((e) => e.keyword)
                : result.items.map((e) => e.keyword);
        final merged = <String>{
          ...source.map((e) => e.trim()).where((e) => e.isNotEmpty),
        };
        final hydrated = merged.take(5).toList(growable: false);
        return hydrated.isEmpty ? fallback : hydrated;
      } catch (_) {
        return fallback;
      }
    });
