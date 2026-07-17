import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class XNiceIconButton extends StatelessWidget {
  const XNiceIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 40,
    this.radius = 14,
    this.filled = false,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double radius;
  final bool filled;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = filled ? AppColors.brand : AppColors.soft;
    final iconColor = filled ? Colors.white : AppColors.muted;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, color: iconColor, size: 20),
            ),
          ),
        ),
        if (showDot)
          Positioned(
            top: 7,
            right: 7,
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: AppColors.coral,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
