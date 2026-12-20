import 'package:flutter/material.dart';
import '../shared/help_common.dart';
import '../shared/help_list_screen.dart';

class ElectricityHelpScreen extends StatelessWidget {
  const ElectricityHelpScreen({super.key});

  static const _helpers = <Helper>[
    Helper(id: 1, name: 'زيد المطيري', role: 'يساعد في الكهرباء • فحص مجاني لأهل الحي', tag: 'من الجيران', price: 45, rate: 4.9, reviews: 142, exp: 7, image: 'assets/images/profiles/zaid.jpg', skills: ['فحص القواطع', 'تمديد التوصيلات', 'حماية من الانقطاع']),
    Helper(id: 2, name: 'يوسف كريم', role: 'أعمال كهربائية آمنة', tag: 'السلامة أولاً', price: 32, rate: 4.8, reviews: 94, exp: 5, image: 'assets/images/profiles/youssef.jpg', skills: ['إضاءة ونجف', 'فحص مفاتيح']),
    Helper(id: 3, name: 'حسن البدر', role: 'يساعد في شواحن الحي', tag: 'الأعلى تقييماً', price: 40, rate: 5.0, reviews: 68, exp: 9, image: 'assets/images/profiles/hassan.jpg', skills: ['تركيب شواحن سيارة', 'إصلاحات ذكية']),
  ];

  static const _wiring = ['تمديد التوصيلات', 'فحص مفاتيح', 'إضاءة ونجف'];
  static const _shortCircuit = ['فحص القواطع', 'حماية من الانقطاع', 'إصلاحات ذكية'];

  @override
  Widget build(BuildContext context) => HelpListScreen(
        eyebrow: 'جيران بيساعدوك - تواصل طوال اليوم',
        title: 'مساعدة في الكهرباء',
        badgeText: 'حضور خلال 15 د',
        badgeIcon: Icons.bolt,
        searchHint: 'ابحث عن مساعدة في الكهرباء...',
        noteTitle: 'سلامتك أولاً',
        noteBody: 'السلامة في الكهرباء تعني اعتماداً مهنياً. اتفقوا على خطوات العمل المناسبة.',
        noteIcon: Icons.verified_user_outlined,
        helpers: _helpers,
        initialQuick: 0,
        matchAny: true,
        quickFilters: [
          QuickFilter('كل الجيران', (h) => true, isAll: true),
          QuickFilter('مساعدة بالتوصيلات', (h) => h.skills.any(_wiring.contains)),
          QuickFilter('إصلاح التماس', (h) => h.skills.any(_shortCircuit.contains)),
        ],
      );
}