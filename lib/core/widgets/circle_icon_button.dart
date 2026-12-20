import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// زرار دائري بأيقونة (رجوع، اتصال، إرسال، إشعارات...)
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 40,
    this.background = AppColors.mint,
    this.foreground = AppColors.primary,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color background;
  final Color foreground;

  /// نقطة حمرا للإشعارات الجديدة
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: background, shape: BoxShape.circle),
            child: Icon(icon, size: size * 0.5, color: foreground),
          ),
          if (badge)
            PositionedDirectional(
              top: 2,
              end: 2,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cream, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
