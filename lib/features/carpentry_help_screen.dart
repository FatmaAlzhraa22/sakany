import 'package:flutter/material.dart';

import '../shared/help_list_screen.dart';

/// شاشة "مساعدة في النجارة".
/// الفنيين بيتجيبوا من TechnicianRepository (Firestore أو محلي).
class CarpentryHelpScreen extends StatelessWidget {
  const CarpentryHelpScreen({super.key});

  static const _furniture = [
    'خزائن مخصصة',
    'خزائن المطبخ',
    'أرفف وتشطيبات',
    'تصميم نجارة CAD',
    'تصليح الأثاث',
  ];
  static const _doors = ['تركيب أبواب', 'مفصلات وأقفال'];

  @override
  Widget build(BuildContext context) => HelpListScreen(
        categoryId: 'carpentry',
        categoryName: 'النجارة',
        eyebrow: 'مساعدة من',
        title: 'مساعدة في النجارة',
        badgeText: '32 جار في الحي',
        badgeIcon: Icons.place_outlined,
        noteTitle: 'المساعدة بروح الجيرة',
        noteBody: 'جيرانك يشاركونك معارفهم في النجارة. اتفقوا على التفاصيل والمقابل قبل بدء المساعدة.',
        noteIcon: Icons.verified_user_outlined,
        initialQuick: 0,
        matchAny: true,
        quickFilters: [
          QuickFilter('كل الجيران', (h) => true, isAll: true),
          QuickFilter('أثاث مخصص', (h) => h.skills.any(_furniture.contains)),
          QuickFilter('إصلاح أبواب وشبابيك', (h) => h.skills.any(_doors.contains)),
        ],
      );
}
