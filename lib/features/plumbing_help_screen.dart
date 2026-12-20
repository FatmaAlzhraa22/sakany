import 'package:flutter/material.dart';
import '../shared/help_common.dart';
import '../shared/help_list_screen.dart';

class PlumbingHelpScreen extends StatelessWidget {
  const PlumbingHelpScreen({super.key});

  static const _helpers = <Helper>[
    Helper(
      id: 1, name: 'طارق منصور', role: 'يساعد في السباكة', tag: 'من الجيران',
      price: 35, rate: 4.9, reviews: 127, exp: 8, today: true,
      image: 'assets/images/profiles/tarek.jpg',
      gallery: [
        'assets/images/gallery/tarek_1.jpg',
        'assets/images/gallery/tarek_2.jpg',
        'assets/images/gallery/tarek_3.jpg',
      ],
      skills: ['تسريب مواسير', 'سخانات المياه', 'الصرف'],
    ),
    Helper(
      id: 2, name: 'خالد الحربي', role: 'أعمال سباكة', tag: 'سريع الرد',
      price: 30, rate: 4.8, reviews: 94, exp: 6, today: true, fast: true,
      image: 'assets/images/profiles/khaled.jpg',
      skills: ['تركيبات الحمام', 'انسداد الصرف'],
    ),
    Helper(
      id: 3, name: 'سامي قاسم', role: 'يساعد في الحي', tag: 'متعاون',
      price: 40, rate: 5.0, reviews: 64, exp: 10, scheduled: true,
      image: 'assets/images/profiles/sami.jpg',
      skills: ['تركيب مضخات', 'كشف التسريب'],
    ),
  ];

  @override
  Widget build(BuildContext context) => HelpListScreen(
        eyebrow: 'جيران بيساعدوك',
        title: 'مساعدة في السباكة',
        badgeText: 'متاحون 24/7',
        badgeIcon: Icons.schedule,
        noteTitle: 'جيران بيساعدوا بعض',
        noteBody: 'المساعدة من أفراد المجتمع. وضّح تفاصيلك على حدة مع جارك.',
        noteIcon: Icons.volunteer_activism_outlined,
        helpers: _helpers,
        initialQuick: 0,
        quickFilters: [
          QuickFilter('★ الأعلى تقييماً', (h) => h.rate >= 4.8),
          QuickFilter('متاح اليوم', (h) => h.today),
          QuickFilter('مقابل محدد', (h) => h.scheduled),
          QuickFilter('سريع', (h) => h.fast),
        ],
      );
}