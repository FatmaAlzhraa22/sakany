import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// صورة المساعد (دائرية) مع نقطة "متصل" اختيارية.
/// لو مفيش imageAsset بتظهر أيقونة شخص (زي الشاشة الرئيسية).
/// لما تضيفي الصور في assets/ مرري المسار: imageAsset: 'assets/images/tarek.jpg'
class HelperAvatar extends StatelessWidget {
  const HelperAvatar({
    super.key,
    this.radius = 26,
    this.imageAsset,
    this.online = false,
  });

  final double radius;
  final String? imageAsset;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.mint,
          backgroundImage: imageAsset == null ? null : AssetImage(imageAsset!),
          child: imageAsset == null
              ? Icon(Icons.person, color: AppColors.primary, size: radius)
              : null,
        ),
        if (online)
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              width: radius * 0.45,
              height: radius * 0.45,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cream, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
