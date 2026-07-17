import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class XNiceListLoadingSkeleton extends StatelessWidget {
  const XNiceListLoadingSkeleton({
    super.key,
    this.itemCount = 4,
    this.showHeader = true,
  });

  final int itemCount;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (showHeader)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _SkeletonBar(width: 120, height: 14),
            ),
          ),
        SliverList.builder(
          itemCount: itemCount,
          itemBuilder: (context, index) {
            return const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _SkeletonCard(),
            );
          },
        ),
      ],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _SkeletonBar(width: double.infinity, height: 120),
          SizedBox(height: 10),
          _SkeletonBar(width: 180, height: 14),
          SizedBox(height: 8),
          _SkeletonBar(width: 140, height: 12),
          SizedBox(height: 8),
          _SkeletonBar(width: 96, height: 12),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
