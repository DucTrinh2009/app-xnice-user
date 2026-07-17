import 'package:onice_user_app/features/home/config/home_content_blocks_fallback.dart';
import 'package:onice_user_app/features/home/models/home_content_block_models.dart';
import 'package:test/test.dart';

void main() {
  test('HomeContentBlock.fromJson parses production content-blocks shape', () {
    final block = HomeContentBlock.fromJson({
      'id': 'staff-carousel',
      'sectionKey': 'staff_carousel',
      'sectionType': 'staffCarousel',
      'entityType': 'staff_branch',
      'order': 40,
      'isActive': true,
      'isView': true,
      'maxItems': 10,
      'contentSource': {'kind': 'static', 'ref': 'MOCK_BRAND_STAFF'},
      'title': {
        'visible': true,
        'align': 'left',
        'placement': 'inside',
        'textByLocale': {'vi': 'Chuyên viên nổi bật'},
      },
      'viewAll': {'enabled': false},
    });

    expect(block.sectionType, 'staffCarousel');
    expect(block.maxItems, 10);
    expect(block.title?.resolveTitle(), 'Chuyên viên nổi bật');
  });

  test('resolveHomeShellContentBlocks filters unsupported section types', () {
    final blocks = resolveHomeShellContentBlocks([
      const HomeContentBlock(
        id: 'x',
        sectionKey: 'event_spotlight',
        order: 70,
        sectionType: 'eventSpotlight',
        isActive: true,
        isView: true,
        maxItems: 6,
        contentSource: HomeContentSource(kind: 'static', ref: 'demo'),
      ),
      homeContentBlocksFallback.first,
    ]);

    expect(blocks.length, 1);
    expect(blocks.first.sectionType, 'scheduleFinder');
  });
}
