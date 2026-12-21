import 'package:flutter/material.dart';

import '../data/app_repositories.dart';
import '../data/models/request_model.dart';
import '../data/models/technician.dart';

const kGreen = Color(0xFF1F5A40);
const kTint = Color(0xFFE6EFE9);
const kLine = Color(0xFFDFE7E2);

/* ───────────── Filters ───────────── */

enum Sort { rating, priceAsc, exp }

class Filters {
  final double cap; // أعلى سعر ممكن في الفلتر
  Sort sort;
  Set<String> skills, tags;
  double maxPrice, minRate;

  Filters(
    this.cap, {
    this.sort = Sort.rating,
    Set<String>? skills,
    Set<String>? tags,
    double? maxPrice,
    this.minRate = 0,
  })  : skills = skills ?? {},
        tags = tags ?? {},
        maxPrice = maxPrice ?? cap;

  Filters copy() => Filters(cap,
      sort: sort, skills: {...skills}, tags: {...tags}, maxPrice: maxPrice, minRate: minRate);

  int get activeCount =>
      skills.length +
      tags.length +
      (maxPrice < cap ? 1 : 0) +
      (minRate > 0 ? 1 : 0) +
      (sort != Sort.rating ? 1 : 0);
}

/* ───────────── Shared widgets ───────────── */

/// صورة بتشتغل مع رابط (http) أو asset، ولو مفيش صورة أو فشلت بتعرض placeholder
class AppImage extends StatelessWidget {
  final String? src;
  final Widget placeholder;
  final BoxFit fit;
  const AppImage({super.key, required this.src, required this.placeholder, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final s = src;
    if (s == null || s.isEmpty) return placeholder;
    Widget err(BuildContext c, Object e, StackTrace? st) => placeholder;
    return s.startsWith('http')
        ? Image.network(s, fit: fit, width: double.infinity, height: double.infinity, errorBuilder: err)
        : Image.asset(s, fit: fit, width: double.infinity, height: double.infinity, errorBuilder: err);
  }
}

Widget pill(String label, bool selected, ValueChanged<bool> onChanged) => FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onChanged,
      showCheckmark: false,
      selectedColor: kGreen,
      backgroundColor: Colors.white,
      side: const BorderSide(color: kLine),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(fontSize: 13, color: selected ? Colors.white : null),
    );

class HelperCard extends StatelessWidget {
  final Technician technician;
  final VoidCallback onRequest, onMessage;
  final VoidCallback? onTap;
  const HelperCard({super.key, required this.technician, required this.onRequest, required this.onMessage, this.onTap});

  @override
  Widget build(BuildContext context) {
    final h = technician;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 54,
                height: 54,
                child: AppImage(
                  src: h.photoUrl,
                  placeholder: Container(
                    color: kTint,
                    alignment: Alignment.center,
                    child: Text(h.name[0], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kGreen)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                  Text(h.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: kTint, borderRadius: BorderRadius.circular(10)),
                    child: Text(h.tag, style: const TextStyle(fontSize: 11, color: kGreen)),
                  ),
                ]),
                const SizedBox(height: 4),
                Text('${h.headline} • ${h.experienceText}', style: const TextStyle(fontSize: 13, color: Colors.black54)),
                const SizedBox(height: 4),
                Text.rich(TextSpan(children: [
                  TextSpan(text: '★ ${h.rating.toStringAsFixed(1)} ', style: const TextStyle(color: Color(0xFFB7791F), fontWeight: FontWeight.bold)),
                  TextSpan(text: '(${h.reviewsCount} تقييم)'),
                ]), style: const TextStyle(fontSize: 13)),
              ]),
            ),
            Column(children: [
              Text('\$${h.hourlyRate.round()}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const Text('/ ساعة', style: TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final s in h.skills)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFF1F4F2), border: Border.all(color: kLine), borderRadius: BorderRadius.circular(8)),
                child: Text(s, style: const TextStyle(fontSize: 12)),
              ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: onRequest,
                icon: const Icon(Icons.calendar_today, size: 16),
                label: const Text('طلب مساعدة'),
                style: FilledButton.styleFrom(backgroundColor: kGreen, minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              onPressed: onMessage,
              icon: const Icon(Icons.chat_bubble_outline, color: kGreen),
              style: IconButton.styleFrom(backgroundColor: kTint, fixedSize: const Size(46, 46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            ),
          ]),
        ]),
      ),
    );
  }
}

/* ───────────── Filter modal ───────────── */

class FilterSheet extends StatefulWidget {
  final Filters initial;
  final List<String> skills, tags;
  final int Function(Filters) countFor;
  const FilterSheet({
    super.key,
    required this.initial,
    required this.skills,
    required this.tags,
    required this.countFor,
  });
  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late Filters f = widget.initial;

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  void _toggle(Set<String> set, String v, bool on) =>
      setState(() => on ? set.add(v) : set.remove(v));

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('الفلاتر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          _title('ترتيب حسب'),
          Wrap(spacing: 8, children: [
            for (final (s, l) in const [
              (Sort.rating, 'الأعلى تقييماً'),
              (Sort.priceAsc, 'الأرخص'),
              (Sort.exp, 'الأكثر خبرة'),
            ])
              pill(l, f.sort == s, (_) => setState(() => f.sort = s)),
          ]),
          _title('نوع المساعدة'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in widget.skills) pill(s, f.skills.contains(s), (on) => _toggle(f.skills, s, on)),
          ]),
          _title('أقصى سعر للساعة: \$${f.maxPrice.round()}'),
          Slider(
            value: f.maxPrice, min: 10, max: f.cap,
            divisions: ((f.cap - 10) / 5).round(), activeColor: kGreen,
            onChanged: (v) => setState(() => f.maxPrice = v),
          ),
          _title('أقل تقييم: ${f.minRate}'),
          Slider(
            value: f.minRate, min: 0, max: 5, divisions: 10, activeColor: kGreen,
            onChanged: (v) => setState(() => f.minRate = v),
          ),
          _title('الحالة'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in widget.tags) pill(t, f.tags.contains(t), (on) => _toggle(f.tags, t, on)),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => f = Filters(f.cap)),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('مسح الكل'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, f),
                style: FilledButton.styleFrom(backgroundColor: kGreen, minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: Text('عرض النتائج (${widget.countFor(f)})'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

/* ───────────── Request modal ───────────── */

class RequestSheet extends StatefulWidget {
  final Technician technician;
  final String categoryName;
  const RequestSheet({super.key, required this.technician, this.categoryName = ''});
  @override
  State<RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<RequestSheet> {
  late String type = widget.technician.skills.isEmpty ? '' : widget.technician.skills.first;
  DateTime date = DateTime.now();
  String slot = 'صباحاً (8 - 12)';
  bool sending = false;
  final note = TextEditingController();

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  /// بينشئ حجز في الـrepository (محلي أو Firestore حسب الربط).
  Future<void> _submit() async {
    if (sending) return;
    final technician = widget.technician;
    final repositories = AppRepositories.instance;
    final user = repositories.currentUser;
    setState(() => sending = true);
    try {
      await repositories.bookings.createBooking(
        RequestModel(
          id: '',
          userId: user.id,
          userName: user.name,
          technicianId: technician.id,
          technicianName: technician.name,
          technicianPhotoUrl: technician.photoUrl,
          categoryId: technician.categoryIds.isEmpty ? '' : technician.categoryIds.first,
          categoryName: widget.categoryName,
          serviceType: type,
          description: note.text.trim(),
          address: user.address,
          timeSlot: slot,
          estimatedPrice: technician.hourlyRate,
          scheduledDate: date,
        ),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('مقدرناش نرسل الطلب: $error'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (d != null) setState(() => date = d);
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.technician;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('طلب مساعدة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: kTint, borderRadius: BorderRadius.circular(12)),
              child: Text('${h.name} • \$${h.hourlyRate.round()} / ساعة'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'نوع المشكلة', border: OutlineInputBorder()),
              items: [for (final s in h.skills) DropdownMenuItem(value: s, child: Text(s))],
              onChanged: (v) => setState(() => type = v!),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event),
              label: Text('${date.year}/${date.month}/${date.day}'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              for (final s in const ['صباحاً (8 - 12)', 'ظهراً (12 - 4)', 'مساءً (4 - 9)'])
                pill(s, slot == s, (_) => setState(() => slot = s)),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: note,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'تفاصيل', hintText: 'اوصف المشكلة باختصار...', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء'))),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: sending ? null : _submit,
                  style: FilledButton.styleFrom(backgroundColor: kGreen),
                  child: sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                        )
                      : const Text('إرسال الطلب'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

/* ───────────── Message modal ───────────── */

class MessageSheet extends StatefulWidget {
  final Technician technician;
  const MessageSheet({super.key, required this.technician});
  @override
  State<MessageSheet> createState() => _MessageSheetState();
}

class _MessageSheetState extends State<MessageSheet> {
  final ctrl = TextEditingController();
  final msgs = <(String, bool)>[('أهلاً! اكتبلي المشكلة وهرد عليك في أقرب وقت.', false)];

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void _send() {
    final t = ctrl.text.trim();
    if (t.isEmpty) return;
    setState(() => msgs.add((t, true)));
    ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.technician.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView(shrinkWrap: true, children: [
                for (final (text, mine) in msgs)
                  Align(
                    alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(color: mine ? kGreen : kTint, borderRadius: BorderRadius.circular(14)),
                      child: Text(text, style: TextStyle(color: mine ? Colors.white : null)),
                    ),
                  ),
              ]),
            ),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  onSubmitted: (_) => _send(),
                  decoration: const InputDecoration(hintText: 'اكتب رسالة...', border: OutlineInputBorder(), isDense: true),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _send, icon: const Icon(Icons.send), style: IconButton.styleFrom(backgroundColor: kGreen)),
            ]),
          ]),
        ),
      ),
    );
  }
}