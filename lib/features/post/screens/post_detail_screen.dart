import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';

/// Post detail — web dùng mock data; API public chưa có trong OnNiceAPI.
/// Màn hình placeholder với gallery cơ bản khi có slug hợp lệ.
class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final slug = widget.slug.trim();
    if (slug.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Bài đăng không hợp lệ')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.lavender.withValues(alpha: 0.25),
                child: const Center(
                  child: Icon(Icons.photo_library_outlined, size: 64),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _titleFromSlug(slug),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bài đăng portfolio',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.magenta,
                        ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'API chi tiết bài đăng tiệm chưa có trên backend. '
                    'Màn hình này sẽ được nối API khi endpoint public sẵn sàng '
                    '(hiện web dùng mock data).',
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Quay lại'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _titleFromSlug(String slug) {
    return slug
        .replaceAll('-', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
