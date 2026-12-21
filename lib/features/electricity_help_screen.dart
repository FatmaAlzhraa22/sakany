import 'package:flutter/material.dart';

import '../shared/help_list_screen.dart';

/// شاشة "مساعدة في الكهرباء".
/// الفنيين بيتجيبوا من TechnicianRepository (Firestore أو محلي).
class ElectricityHelpScreen extends StatelessWidget {
  const ElectricityHelpScreen({super.key});

  static const _wiring = ['تمديد التوصيلات', 'فحص مفاتيح', 'إضاءة ونجف'];
  static const _shortCircuit = ['فحص القواطع', 'حماية من الانقطاع', 'إصلاحات ذكية'];

  @override
  Widget build(BuildContext context) => HelpListScreen(
        categoryId: 'electricity',
        categoryName: 'الكهرباء',
        eyebrow: 'جيران بيساعدوك - تواصل طوال اليوم',
        title: 'مساعدة في الكهرباء',
        badgeText: 'حضور خلال 15 د',
        badgeIcon: Icons.bolt,
        searchHint: 'ابحث عن مساعدة في الكهرباء...',
        noteTitle: 'سلامتك أولاً',
        noteBody: 'السلامة في الكهرباء تعني اعتماداً مهنياً. اتفقوا على خطوات العمل المناسبة.',
        noteIcon: Icons.verified_user_outlined,
        initialQuick: 0,
        matchAny: true,
        quickFilters: [
          QuickFilter('كل الجيران', (h) => true, isAll: true),
          QuickFilter('مساعدة بالتوصيلات', (h) => h.skills.any(_wiring.contains)),
          QuickFilter('إصلاح التماس', (h) => h.skills.any(_shortCircuit.contains)),
        ],
      );
}
