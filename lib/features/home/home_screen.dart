import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/search_field.dart';
import '../../data/app_repositories.dart';
import '../../logic/cubits/auth_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<(String, IconData, int, String?)> _services = [
    ('السباكة', Icons.water_drop_outlined, 24, '/help/plumbing'),
    ('الكهرباء', Icons.bolt_outlined, 32, '/help/electricity'),
    ('النجارة', Icons.handyman_outlined, 18, '/help/carpentry'),
    ('التوصيل', Icons.delivery_dining_outlined, 40, '/delivery'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'أهلاً ${AppRepositories.instance.currentUser.name}',
                  style: textTheme.headlineMedium,
                ),
              ),
              IconButton(
                tooltip: 'تسجيل الخروج',
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.textMuted,
                ),
                onPressed: () => context.read<AuthCubit>().signOut(),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('جيرانك دايماً جنبك', style: textTheme.bodySmall),
          const SizedBox(height: 16),
          const SearchField(hint: 'ابحث عن مساعدة أو شقة...'),
          const SizedBox(height: 20),

          // كارت "محتاج مساعدة في البيت؟"
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    VerifiedBadge(),
                    SizedBox(width: 6),
                    Text('جيران لبعض',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('محتاج مساعدة في البيت؟', style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('تواصل مع الجيران للمساعدة في احتياجات البيت',
                    style: textTheme.bodySmall),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'اكتشف الآن',
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => context.push('/help/plumbing'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text('تحتاج إيه النهارده؟', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('اختر القسم المناسب لك', style: textTheme.bodySmall),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              for (final s in _services)
                AppCard(
                  onTap: () {
                    final path = s.$4;
                    if (path != null) {
                      context.push(path);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('الخدمة دي قريباً')),
                      );
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.mint,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusSm),
                            ),
                            child: Icon(s.$2, color: AppColors.primary),
                          ),
                          Text('${s.$3} جار',
                              style: textTheme.bodySmall),
                        ],
                      ),
                      Text(s.$1, style: textTheme.titleMedium),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),

          Text('مساعدين مقترحين', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 8,
            children: [
              AppChip(label: 'الأعلى تقييماً', selected: true),
              AppChip(label: 'متاح اليوم'),
              AppChip(label: 'الأقرب'),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            onTap: () => context.push('/book'), // يفتح شاشة طلب خدمة
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.mint,
                  child: Icon(Icons.person, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('طارق منصور', style: textTheme.titleMedium),
                          const SizedBox(width: 6),
                          const VerifiedBadge(size: 15),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('مساعد في السباكة • خبرة 8 سنوات',
                          style: textTheme.bodySmall),
                      const SizedBox(height: 4),
                      const RatingBadge(rating: 4.9, count: 124),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 90), // مسافة للـ bottom nav
        ],
      ),
    );
  }
}
