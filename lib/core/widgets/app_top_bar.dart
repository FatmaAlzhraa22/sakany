import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'circle_icon_button.dart';

/// الهيدر الموحد: زرار رجوع + "سكني" صغير فوق العنوان + شيب اللغة + أزرار إضافية.
/// بيتستخدم كـ appBar في Scaffold، أو جوه Column (زي شاشة طلباتي).
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final bool showBack;

  /// لو متحدد بيحل مكان زرار الرجوع (زي لوجو سكني في طلباتي)
  final Widget? leading;

  /// أزرار بعد شيب اللغة (إشعارات، بروفايل...)
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lead = leading ??
        (showBack
            ? CircleIconButton(
                icon: Icons.arrow_back_rounded, // في RTL بتبقى →
                onTap: () => _back(context),
              )
            : null);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (lead != null) ...[lead, const SizedBox(width: 12)],
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('سكني',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textMuted)),
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const Spacer(),
                const _LanguageChip(),
                for (final a in actions) ...[const SizedBox(width: 8), a],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.language_rounded, size: 14, color: AppColors.primary),
          SizedBox(width: 4),
          Text('EN | ع',
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
        ],
      ),
    );
  }
}
