import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/media_url.dart';
import '../models/service_list_models.dart';

const _primaryGreen = Color(0xFF16A34A);
const _ink = Color(0xFF101828);
const _muted = Color(0xFF667085);

class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service});

  final ServiceListItem service;

  @override
  Widget build(BuildContext context) {
    final imageUrl = resolveMediaUrl(service.imageUrl);
    final price = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
    ).format(service.basePrice);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: 104,
                height: 104,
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
                    if (service.isHot)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: _Badge(
                          label: 'Hot',
                          color: const Color(0xFFEF4444),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (service.serviceGroupName.isNotEmpty)
                    Text(
                      service.serviceGroupName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: _primaryGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  const SizedBox(height: 3),
                  Text(
                    service.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    [
                      service.brandName,
                      if (service.brandAddress != null &&
                          service.brandAddress!.isNotEmpty)
                        service.brandAddress,
                    ].join(' • '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _muted,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.favorite_border,
                        size: 14,
                        color: _muted,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${service.totalLikes}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.event_available_outlined,
                        size: 14,
                        color: _muted,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${service.totalBookings} lượt book',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              price,
                              style: Theme.of(
                                context,
                              ).textTheme.titleSmall?.copyWith(
                                color: _primaryGreen,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${service.durationMinutes} phút',
                              style: Theme.of(
                                context,
                              ).textTheme.labelSmall?.copyWith(
                                color: _muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (service.isOnlineBookable)
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onPressed:
                              () => context.push(
                                '/product/${service.productRouteSlug}',
                              ),
                          child: const Text('Đặt lịch hẹn'),
                        )
                      else
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed:
                              () => context.push(
                                '/product/${service.productRouteSlug}',
                              ),
                          child: const Text('Xem'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.brandSoft,
      child: const Center(
        child: Icon(Icons.spa_outlined, color: _primaryGreen, size: 28),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
