import 'package:flutter/material.dart';
import '../shared/help_common.dart';
import '../shared/help_list_screen.dart';

class CarpentryHelpScreen extends StatelessWidget {
  const CarpentryHelpScreen({super.key});

  static const _helpers = <Helper>[
    Helper(id: 1, name: 'عمر فاروق', role: 'يساعد في النجارة • أعمال خشبية بدوية', tag: 'المجال السكني', price: 42, rate: 4.9, reviews: 78, exp: 9, image: 'assets/images/profiles/omar.jpg', skills: ['خزائن مخصصة', 'أرضيات خشبية', 'تركيب أبواب']),
    Helper(id: 2, name: 'فهد الشهري', role: 'أعمال نجارة عصرية', tag: 'متصل الآن', price: 38, rate: 4.8, reviews: 52, exp: 6, image: 'assets/images/profiles/fahd.jpg', skills: ['أرفف وتشطيبات', 'تصميم نجارة CAD', 'خزائن المطبخ']),
    Helper(id: 3, name: 'بلال نبيل', role: 'إصلاحات خشبية بسيطة', tag: 'سريع الرد', price: 34, rate: 5.0, reviews: 34, exp: 11, image: 'assets/images/profiles/bilal.jpg', skills: ['تصليح الأثاث', 'إصلاح الهياكل', 'مفصلات وأقفال']),
  ];

  static const _furniture = ['خزائن مخصصة', 'خزائن المطبخ', 'أرفف وتشطيبات', 'تصميم نجارة CAD', 'تصليح الأثاث'];
  static const _doors = ['تركيب أبواب', 'مفصلات وأقفال'];

  @override
  Widget build(BuildContext context) => HelpListScreen(
        eyebrow: 'مساعدة من',
        title: 'مساعدة في النجارة',
        badgeText: '32 جار في الحي',
        badgeIcon: Icons.place_outlined,
        noteTitle: 'المساعدة بروح الجيرة',
        noteBody: 'جيرانك يشاركونك معارفهم في النجارة. اتفقوا على التفاصيل والمقابل قبل بدء المساعدة.',
        noteIcon: Icons.verified_user_outlined,
        helpers: _helpers,
        initialQuick: 0,
        matchAny: true,
        quickFilters: [
          QuickFilter('كل الجيران', (h) => true, isAll: true),
          QuickFilter('أثاث مخصص', (h) => h.skills.any(_furniture.contains)),
          QuickFilter('إصلاح أبواب وشبابيك', (h) => h.skills.any(_doors.contains)),
        ],
      );
}