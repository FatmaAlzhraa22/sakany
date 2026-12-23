import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// صورة الشقة: بتحمّل من النت لو المسار http، وغير كده بتعتبره ملف في assets.
/// لو الصورة مش موجودة أو التحميل فشل، بتعرض أيقونة بدل ما الشاشة تكسر.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.path,
    this.height,
    this.width = double.infinity,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String? path;
  final double? height;
  final double width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final value = path?.trim() ?? '';
    final isNetwork =
        value.startsWith('http://') || value.startsWith('https://');

    Widget image;
    if (value.isEmpty) {
      image = _placeholder();
    } else if (isNetwork) {
      image = Image.network(
        value,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else {
      image = Image.asset(
        value,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    final radius = borderRadius;
    if (radius == null) return image;
    return ClipRRect(borderRadius: radius, child: image);
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      color: AppColors.mint,
      child: const Icon(
        Icons.home_rounded,
        size: 46,
        color: AppColors.primary,
      ),
    );
  }
}
