import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/media_url.dart';
import '../../branch/models/branch_list_models.dart';

const _ink = Color(0xFF101828);
const _muted = Color(0xFF667085);

class BranchCard extends StatelessWidget {
  const BranchCard({super.key, required this.branch});

  final BranchListItem branch;

  @override
  Widget build(BuildContext context) {
    final imageUrl = resolveMediaUrl(branch.banner ?? branch.avatar);
    final servicePreview = branch.services
        .map((s) => s.name)
        .take(2)
        .join(' · ');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => context.push('/shop/${branch.shopRouteSlug}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageUrl != null
                        ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholder(),
                        )
                        : _placeholder(),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: _Badge(
                        label:
                            branch.totalLikeCount > 0
                                ? '${branch.totalLikeCount} yêu thích'
                                : 'xNice chọn',
                      ),
                    ),
                    if (branch.isHeadOffice)
                      const Positioned(
                        right: 12,
                        top: 12,
                        child: _Badge(label: 'Trụ sở'),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      branch.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    if (branch.address != null &&
                        branch.address!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        branch.address!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _muted,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: Color(0xFFFFB547),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '4.8',
                          style: Theme.of(
                            context,
                          ).textTheme.labelMedium?.copyWith(
                            color: _ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.event_available_outlined,
                          size: 17,
                          color: AppColors.brand,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${branch.totalBookingCount} lịch',
                          style: Theme.of(
                            context,
                          ).textTheme.labelMedium?.copyWith(
                            color: _muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (servicePreview.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        servicePreview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.brand.withValues(alpha: 0.95),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.brandSoft,
      child: const Center(
        child: Icon(Icons.storefront_outlined, color: AppColors.brand, size: 34),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
