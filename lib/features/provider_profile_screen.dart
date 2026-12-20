import 'package:flutter/material.dart';
import '../shared/help_common.dart';

class Review {
  final String name, text, when;
  final double rate;
  const Review(this.name, this.rate, this.text, this.when);
}

const _sampleReviews = <Review>[
  Review('سارة العتيبي', 5.0, 'وصل في الموعد تماماً وأصلح تسريب المطبخ بسرعة ونظافة. أنصح بالتعامل معه.', 'قبل يومين'),
  Review('محمد الدوسري', 4.9, 'عمل متقن في تركيب السخان وشرح واضح للتفاصيل والمقابل متفق عليه مسبقاً.', 'قبل أسبوع'),
];

class ProviderProfileScreen extends StatelessWidget {
  final Helper helper;
  final String? bio;
  final int? completedJobs, responseMinutes;

  /// لو null بياخد الصور من helper.gallery
  final List<String?>? gallery; // ← تعديل
  final List<Review> reviews;

  const ProviderProfileScreen({
    super.key,
    required this.helper,
    this.bio,
    this.completedJobs,
    this.responseMinutes,
    this.gallery, // ← تعديل
    this.reviews = _sampleReviews,
  });

  Widget _card(String title, Widget child, {Widget? trailing}) => Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: kLine)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            ?trailing,
          ]),
          const SizedBox(height: 12),
          child,
        ]),
      );

  Widget _stat(String value, String label) => Expanded(
        child: Column(children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kGreen)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
      );

  Widget _chip(String t, {Color? bg}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg ?? const Color(0xFFF1F4F2), border: Border.all(color: kLine), borderRadius: BorderRadius.circular(8)),
        child: Text(t, style: const TextStyle(fontSize: 12)),
      );

  Widget _photoPlaceholder() => Container(color: kTint, alignment: Alignment.center, child: const Icon(Icons.image_outlined, color: kGreen));

  void _openPhoto(BuildContext context, String? src) => showDialog(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(children: [
            SizedBox(
              height: 360,
              child: InteractiveViewer(
                child: AppImage(src: src, fit: BoxFit.contain, placeholder: const Center(child: Icon(Icons.image_outlined, color: Colors.white54, size: 48))),
              ),
            ),
            PositionedDirectional(
              top: 4,
              end: 4,
              child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final h = helper;
    final photos = gallery ?? (h.gallery.isEmpty ? const <String?>[null, null, null] : h.gallery); // ← تعديل
    final about = bio ?? 'بساعد جيراني في ${h.skills.join('، ')} بخبرة ${h.expText}. أتفق معاك على التفاصيل والمقابل قبل ما نبدأ.';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: const BackButton(),
        title: const Text('الملف الشخصي لمقدم الخدمة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الملف الشخصي'), behavior: SnackBarBehavior.floating)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 14, bottom: 16),
        children: [
          // الهيدر
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: kLine)),
            child: Column(children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: AppImage(
                      src: h.image,
                      placeholder: Container(color: kTint, alignment: Alignment.center, child: Text(h.name[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kGreen))),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(h.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 4),
                      const Icon(Icons.verified, size: 18, color: kGreen),
                    ]),
                    const SizedBox(height: 4),
                    Text('${h.role} • ${h.tag}', style: const TextStyle(fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 4),
                    Text.rich(TextSpan(children: [
                      TextSpan(text: '★ ${h.rate.toStringAsFixed(1)} ', style: const TextStyle(color: Color(0xFFB7791F), fontWeight: FontWeight.bold)),
                      TextSpan(text: '(${h.reviews} تقييم)'),
                    ]), style: const TextStyle(fontSize: 13)),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: kTint, borderRadius: BorderRadius.circular(10)),
                  child: Column(children: [
                    Text('\$${h.price}', style: const TextStyle(fontWeight: FontWeight.bold, color: kGreen)),
                    const Text('/ ساعة', style: TextStyle(fontSize: 11)),
                  ]),
                ),
              ]),
              const Divider(height: 24, color: kLine),
              Row(children: [
                _stat('${completedJobs ?? h.reviews + 57}', 'مهمة مكتملة'),
                _stat('${h.exp} سنوات', 'الخبرة'),
                _stat('${responseMinutes ?? 15} د', 'سرعة الرد'),
              ]),
            ]),
          ),

          _card('نبذة مهنية', Text(about, style: const TextStyle(height: 1.7, color: Colors.black87))),

          _card('المهارات والخدمات المقدمة', Wrap(spacing: 8, runSpacing: 8, children: [for (final s in h.skills) _chip(s)])),

          _card(
            'معرض الأعمال السابقة',
            trailing: Text('${photos.length} صور', style: const TextStyle(fontSize: 12, color: Colors.black54)), // ← تعديل
            SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length, // ← تعديل
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (c, i) => GestureDetector(
                  onTap: () => _openPhoto(c, photos[i]), // ← تعديل
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(width: 110, child: AppImage(src: photos[i], placeholder: _photoPlaceholder())), // ← تعديل
                  ),
                ),
              ),
            ),
          ),

          _card(
            'ساعات العمل المتاحة',
            trailing: _chip('متاح اليوم', bg: kTint),
            Column(children: const [
              _HoursRow('السبت - الخميس', '8:00 ص - 6:00 م'),
              SizedBox(height: 8),
              _HoursRow('حالات الطوارئ (تسريب المياه)', 'متاح 24/7'),
            ]),
          ),

          _card(
            'تقييمات الجيران',
            trailing: Text('${h.reviews} تقييم', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            Column(children: [
              for (final r in reviews)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF6F9F7), borderRadius: BorderRadius.circular(14), border: Border.all(color: kLine)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                      Text('★ ${r.rate.toStringAsFixed(1)}', style: const TextStyle(color: Color(0xFFB7791F), fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 6),
                    Text(r.text, style: const TextStyle(fontSize: 13, height: 1.6)),
                    const SizedBox(height: 6),
                    Text(r.when, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ]),
                ),
            ]),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: kLine))),
        child: SafeArea(
          top: false,
          child: Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () async {
                  final sent = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    backgroundColor: Colors.white,
                    builder: (_) => RequestSheet(helper: h),
                  );
                  if (sent == true && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إرسال طلبك لـ ${h.name}'), behavior: SnackBarBehavior.floating));
                  }
                },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: const Text('اطلب مساعدة'),
                style: FilledButton.styleFrom(backgroundColor: kGreen, minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                backgroundColor: Colors.white,
                builder: (_) => MessageSheet(helper: h),
              ),
              icon: const Icon(Icons.chat_bubble_outline, size: 18),
              label: const Text('محادثة'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            ),
          ]),
        ),
      ),
    );
  }
}

class _HoursRow extends StatelessWidget {
  final String label, value;
  const _HoursRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ]);
}