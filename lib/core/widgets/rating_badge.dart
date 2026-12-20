import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// بادج التقييم (نجمة + رقم + عدد التقييمات)
class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.rating, this.count});

  final double rating;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 16, color: AppColors.star),
        const SizedBox(width: 3),
        Text(rating.toStringAsFixed(1),
            style: const TextStyle(
                fontSize: 12.5, fontWeight: FontWeight.w800)),
        if (count != null) ...[
          const SizedBox(width: 4),
          Text('($count)',
              style: const TextStyle(
                  fontSize: 11.5, color: AppColors.textMuted)),
        ],
      ],
    );
  }
}

/// أيقونة التوثيق (درع)
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 16});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.verified_user_rounded,
        size: size, color: AppColors.primary);
  }
}
