import 'package:flutter/material.dart';

import '../shared/help_list_screen.dart';

/// شاشة "مساعدة في السباكة".
/// الفنيين بيتجيبوا من TechnicianRepository (Firestore أو محلي).
class PlumbingHelpScreen extends StatelessWidget {
  const PlumbingHelpScreen({super.key});

  @override
  Widget build(BuildContext context) => HelpListScreen(
        categoryId: 'plumbing',
        categoryName: 'السباكة',
        eyebrow: 'جيران بيساعدوك',
        title: 'مساعدة في السباكة',
        badgeText: 'متاحون 24/7',
        badgeIcon: Icons.schedule,
        noteTitle: 'جيران بيساعدوا بعض',
        noteBody: 'المساعدة من أفراد المجتمع. وضّح تفاصيلك على حدة مع جارك.',
        noteIcon: Icons.volunteer_activism_outlined,
        initialQuick: 0,
        quickFilters: [
          QuickFilter('★ الأعلى تقييماً', (h) => h.rating >= 4.8),
          QuickFilter('متاح اليوم', (h) => h.isAvailableToday),
          QuickFilter('مقابل محدد', (h) => h.acceptsScheduled),
          QuickFilter('سريع', (h) => h.isFastResponder),
        ],
      );
}
