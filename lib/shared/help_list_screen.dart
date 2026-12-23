import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/app_repositories.dart';
import '../data/models/technician.dart';
import '../features/provider_profile_screen.dart';
import 'help_common.dart';

/// توحيد الحروف العربية عشان البحث يلقط (أ/ا، ة/ه، ى/ي، وبدون تشكيل)
String _norm(String s) => s
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .toLowerCase()
    .trim();

/// فلتر سريع (الشيبس اللي تحت البحث)
class QuickFilter {
  final String label;
  final bool Function(Technician) test;
  final bool isAll; // زي "كل الجيران": بيلغي باقي الشيبس
  const QuickFilter(this.label, this.test, {this.isAll = false});
}

/// القالب المشترك لأي اسكرينة "مساعدة في ..."
///
/// البيانات بتيجي من TechnicianRepository (Firestore أو محلي)،
/// مش من ليستة ثابتة جوه الشاشة.
class HelpListScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final String eyebrow, title, badgeText, noteTitle, noteBody;
  final IconData badgeIcon, noteIcon;
  final List<QuickFilter> quickFilters;
  final int? initialQuick; // الشيب المختار من البداية
  final bool matchAny; // true = أي شيب مختار يكفي، false = لازم كلهم
  final String searchHint;

  const HelpListScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.eyebrow,
    required this.title,
    required this.badgeText,
    required this.badgeIcon,
    required this.noteTitle,
    required this.noteBody,
    required this.noteIcon,
    required this.quickFilters,
    this.initialQuick,
    this.matchAny = false,
    this.searchHint = 'ابحث بالاسم أو نوع المساعدة...',
  });

  @override
  State<HelpListScreen> createState() => _HelpListScreenState();
}

class _HelpListScreenState extends State<HelpListScreen> {
  late final Stream<List<Technician>> _technicians = AppRepositories
      .instance.technicians
      .watchTechnicians(categoryId: widget.categoryId);

  late final Set<int> quick = {if (widget.initialQuick != null) widget.initialQuick!};
  Filters? _filters;
  String query = '';

  Filters _filtersFor(double cap) {
    final current = _filters;
    if (current == null) {
      return _filters = Filters(cap);
    }
    if (current.cap != cap) {
      return _filters = Filters(
        cap,
        sort: current.sort,
        skills: current.skills,
        tags: current.tags,
        maxPrice: current.maxPrice > cap ? cap : current.maxPrice,
        minRate: current.minRate,
      );
    }
    return current;
  }

  List<Technician> _apply(List<Technician> technicians, Filters f) {
    final active = [for (final i in quick) widget.quickFilters[i]].where((q) => !q.isAll).toList();

    final words = _norm(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

    final r = technicians.where((h) {
      if (words.isNotEmpty) {
        final hay = _norm('${h.name} ${h.headline} ${h.tag} ${h.skills.join(' ')}');
        if (!words.every(hay.contains)) return false;
      }
      if (f.skills.isNotEmpty && !h.skills.any(f.skills.contains)) return false;
      if (h.hourlyRate > f.maxPrice || h.rating < f.minRate) return false;
      if (f.tags.isNotEmpty && !f.tags.contains(h.tag)) return false;
      if (active.isNotEmpty) {
        final ok = widget.matchAny ? active.any((q) => q.test(h)) : active.every((q) => q.test(h));
        if (!ok) return false;
      }
      return true;
    }).toList();

    r.sort(switch (f.sort) {
      Sort.rating => (a, b) => b.rating.compareTo(a.rating),
      Sort.priceAsc => (a, b) => a.hourlyRate.compareTo(b.hourlyRate),
      Sort.exp => (a, b) => b.experienceYears.compareTo(a.experienceYears),
    });
    return r;
  }

  void _tapQuick(int i, bool on) => setState(() {
        if (widget.quickFilters[i].isAll) {
          quick
            ..clear()
            ..add(i);
          return;
        }
        on ? quick.add(i) : quick.remove(i);
        quick.removeWhere((j) => widget.quickFilters[j].isAll);
        if (quick.isEmpty) {
          final all = widget.quickFilters.indexWhere((q) => q.isAll);
          if (all >= 0) quick.add(all);
        }
      });

  void _resetAll(double cap) => setState(() {
        _filters = Filters(cap);
        quick.clear();
        if (widget.initialQuick != null) quick.add(widget.initialQuick!);
        query = '';
      });

  Future<void> _openFilters(List<Technician> technicians) async {
    final f = _filtersFor(_cap(technicians));
    final result = await showModalBottomSheet<Filters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => FilterSheet(
        initial: f.copy(),
        skills: {for (final h in technicians) ...h.skills}.toList(),
        tags: {for (final h in technicians) h.tag}.toList(),
        countFor: (next) => _apply(technicians, next).length,
      ),
    );
    if (result != null) setState(() => _filters = result);
  }

  Future<void> _openRequest(Technician h) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => RequestSheet(technician: h, categoryName: widget.categoryName),
    );
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إرسال طلبك لـ ${h.name}'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  void _openMessage(Technician h) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: Colors.white,
        builder: (_) => MessageSheet(technician: h),
      );

  double _cap(List<Technician> technicians) {
    if (technicians.isEmpty) return 100;
    final max = technicians
        .map((h) => h.hourlyRate)
        .reduce((a, b) => a > b ? a : b);
    return ((max / 10).ceil() * 10).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Technician>>(
          stream: _technicians,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _message(
                'مقدرناش نحمّل الفنيين',
                'لو دي أول مرة، قاعدة البيانات ممكن تكون محتاجة فهرس (index) '
                'للطلب ده. افتح الـConsole وهتلاقي لينك جاهز لإنشائه.',
                details: snapshot.error.toString(),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator(color: kGreen));
            }
            final technicians = snapshot.data!;
            if (technicians.isEmpty) {
              return _message('مفيش فنيين متاحين في القسم ده', 'جرّب تاني بعد شوية.');
            }
            return _content(context, technicians);
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (i) => context.go(const ['/', '/apartments', '/messages', '/requests'][i]),
        backgroundColor: Colors.white,
        indicatorColor: kTint,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: kGreen), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.apartment_outlined), label: 'الشقق'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'الرسائل'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'طلباتي'),
        ],
      ),
    );
  }

  Widget _message(String title, String body, {String? details}) => Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.black38, size: 36),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Colors.black54)),
            if (details != null) ...[
              const SizedBox(height: 12),
              SelectableText(
                details,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.black45),
              ),
            ],
          ]),
        ),
      );

  Widget _content(BuildContext context, List<Technician> technicians) {
    final cap = _cap(technicians);
    final filters = _filtersFor(cap);
    final list = _apply(technicians, filters);
    final n = filters.activeCount;

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.eyebrow, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 2),
                Text(widget.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: Colors.white, border: Border.all(color: kLine), borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(widget.badgeIcon, size: 14),
                const SizedBox(width: 4),
                Text(widget.badgeText, style: const TextStyle(fontSize: 12)),
              ]),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            Badge(
              isLabelVisible: n > 0,
              label: Text('$n'),
              child: Material(
                color: kGreen,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _openFilters(technicians),
                  child: const SizedBox(width: 46, height: 46, child: Icon(Icons.tune, color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: EdgeInsets.zero,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kLine)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kLine)),
                ),
              ),
            ),
          ]),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              for (var i = 0; i < widget.quickFilters.length; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: pill(widget.quickFilters[i].label, quick.contains(i), (on) => _tapQuick(i, on)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(children: [
              Text(query.trim().isEmpty ? 'مفيش نتائج بالفلاتر دي.' : 'مفيش نتائج لـ "${query.trim()}"', style: const TextStyle(color: Colors.black54)),
              TextButton(onPressed: () => _resetAll(cap), child: const Text('مسح البحث والفلاتر')),
            ]),
          )
        else
          for (final h in list)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: HelperCard(
                technician: h,
                onRequest: () => _openRequest(h),
                onMessage: () => _openMessage(h),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProviderProfileScreen(
                      technician: h,
                      categoryName: widget.categoryName,
                    ),
                  ),
                ),
              ),
            ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: kTint, borderRadius: BorderRadius.circular(16), border: Border.all(color: kLine)),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.noteTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(widget.noteBody, style: const TextStyle(fontSize: 13)),
              ]),
            ),
            const SizedBox(width: 10),
            CircleAvatar(backgroundColor: Colors.white, child: Icon(widget.noteIcon, color: kGreen)),
          ]),
        ),
      ],
    );
  }
}
