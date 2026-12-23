import 'package:flutter/material.dart';

import '../data/app_repositories.dart';
import '../data/models/review_model.dart';
import '../data/models/technician.dart';
import 'provider/provider_profile_edit_screen.dart';
import 'provider/technician_requests_screen.dart';
import '../shared/help_common.dart';

/// الملف الشخصي لمقدم الخدمة.
/// البيانات من Technician + التقييمات من TechnicianRepository.
class ProviderProfileScreen extends StatelessWidget {
  final Technician technician;
  final String categoryName;
  final String? bio;
  final int? completedJobs, responseMinutes;

  /// لو null بياخد الصور من technician.gallery
  final List<String?>? gallery;
  final List<ReviewModel>? reviews;

  const ProviderProfileScreen({
    super.key,
    required this.technician,
    this.categoryName = '',
    this.bio,
    this.completedJobs,
    this.responseMinutes,
    this.gallery,
    this.reviews,
  });

  /// مصدر التقييمات اللي البروفايل بيقرأ منه (نفسه اللي كارت التقييمات بيستخدمه).
  Stream<List<ReviewModel>> _reviewsStream(Technician h) => reviews != null
      ? Stream<List<ReviewModel>>.value(reviews!)
      : AppRepositories.instance.technicians.watchReviews(h.id);

  /// المتوسط والعدد بيتحسبوا من التقييمات نفسها، لأن rating وreviewsCount
  /// على مستند الفني القواعد بتمنع العميل يعدّلهم. لو لسه مفيش تقييمات
  /// بنرجع للحقول المخزّنة عشان البروفايل ما يبانش صفر.
  (double, int) _ratingAndCount(Technician h, List<ReviewModel>? items) {
    final list = items ?? const <ReviewModel>[];
    if (list.isEmpty) return (h.rating, h.reviewsCount);
    final total = list.fold<double>(0, (sum, review) => sum + review.rating);
    return (total / list.length, list.length);
  }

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
    final h = technician;
    final photos = gallery ?? (h.gallery.isEmpty ? const <String?>[null, null, null] : h.gallery);
    final about = bio ??
        (h.bio.isNotEmpty
            ? h.bio
            : 'بساعد جيراني في ${h.skills.join('، ')} ${h.experienceText}. أتفق معاك على التفاصيل والمقابل قبل ما نبدأ.');
    final hours = h.workingHours.isEmpty
        ? const <String, String>{'السبت - الخميس': '8:00 ص - 6:00 م'}
        : h.workingHours;

    final currentUser = AppRepositories.instance.currentUser;
    // ملكية البروفايل بتيجي من ownerId، مش من users/{uid}.technicianId،
    // لأن القواعد ما بتسمحش للعميل يكتب technicianId في مستند المستخدم.
    final canEdit = h.ownerId.isNotEmpty && h.ownerId == currentUser.id;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: const BackButton(),
        title: const Text('الملف الشخصي لمقدم الخدمة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          if (canEdit)
            IconButton(
              tooltip: 'الطلبات الجاية',
              icon: const Icon(Icons.assignment_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TechnicianRequestsScreen(technician: h),
                ),
              ),
            ),
          if (canEdit)
            IconButton(
              tooltip: 'تعديل بروفايلي',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProviderProfileEditScreen(technician: h)),
              ),
            ),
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
                      src: h.photoUrl,
                      placeholder: Container(color: kTint, alignment: Alignment.center, child: Text(h.name.isEmpty ? '?' : h.name[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kGreen))),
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
                    Text('${h.headline} • ${h.tag}', style: const TextStyle(fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 4),
                    StreamBuilder<List<ReviewModel>>(
                      stream: _reviewsStream(h),
                      builder: (context, snapshot) {
                        final (rating, count) = _ratingAndCount(h, snapshot.data);
                        return Text.rich(TextSpan(children: [
                          TextSpan(text: '★ ${rating.toStringAsFixed(1)} ', style: const TextStyle(color: Color(0xFFB7791F), fontWeight: FontWeight.bold)),
                          TextSpan(text: '($count تقييم)'),
                        ]), style: const TextStyle(fontSize: 13));
                      },
                    ),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: kTint, borderRadius: BorderRadius.circular(10)),
                  child: Column(children: [
                    Text('\$${h.hourlyRate.round()}', style: const TextStyle(fontWeight: FontWeight.bold, color: kGreen)),
                    const Text('/ ساعة', style: TextStyle(fontSize: 11)),
                  ]),
                ),
              ]),
              const Divider(height: 24, color: kLine),
              Row(children: [
                _stat('${completedJobs ?? h.completedJobs}', 'مهمة مكتملة'),
                _stat('${h.experienceYears} سنوات', 'الخبرة'),
                _stat('${responseMinutes ?? h.responseMinutes} د', 'سرعة الرد'),
              ]),
            ]),
          ),

          _card('نبذة مهنية', Text(about, style: const TextStyle(height: 1.7, color: Colors.black87))),

          _card('المهارات والخدمات المقدمة', Wrap(spacing: 8, runSpacing: 8, children: [for (final s in h.skills) _chip(s)])),

          _card(
            'معرض الأعمال السابقة',
            trailing: Text('${photos.length} صور', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (c, i) => GestureDetector(
                  onTap: () => _openPhoto(c, photos[i]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(width: 110, child: AppImage(src: photos[i], placeholder: _photoPlaceholder())),
                  ),
                ),
              ),
            ),
          ),

          _card(
            'ساعات العمل المتاحة',
            trailing: _chip(h.isAvailableToday ? 'متاح اليوم' : 'بالموعد', bg: kTint),
            Column(children: [
              for (final entry in hours.entries) ...[
                _HoursRow(entry.key, entry.value),
                if (entry.key != hours.keys.last) const SizedBox(height: 8),
              ],
            ]),
          ),

          _card(
            'تقييمات الجيران',
            trailing: StreamBuilder<List<ReviewModel>>(
              stream: _reviewsStream(h),
              builder: (context, snapshot) {
                final (_, count) = _ratingAndCount(h, snapshot.data);
                return Text('$count تقييم', style: const TextStyle(fontSize: 12, color: Colors.black54));
              },
            ),
            reviews != null
                ? _reviewsList(reviews!)
                : StreamBuilder<List<ReviewModel>>(
                    stream: AppRepositories.instance.technicians.watchReviews(h.id),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text('مقدرناش نحمّل التقييمات دلوقتي.', style: TextStyle(fontSize: 13, color: Colors.black54));
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(color: kGreen)));
                      }
                      final items = snapshot.data!;
                      if (items.isEmpty) {
                        return const Text('لسه مفيش تقييمات مكتوبة للفني ده.', style: TextStyle(fontSize: 13, color: Colors.black54));
                      }
                      return _reviewsList(items);
                    },
                  ),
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
                    builder: (_) => RequestSheet(technician: h, categoryName: categoryName),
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
                builder: (_) => MessageSheet(technician: h),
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

  Widget _reviewsList(List<ReviewModel> items) => Column(children: [
        for (final r in items)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFF6F9F7), borderRadius: BorderRadius.circular(14), border: Border.all(color: kLine)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(r.userName, style: const TextStyle(fontWeight: FontWeight.bold))),
                Text('★ ${r.rating.toStringAsFixed(1)}', style: const TextStyle(color: Color(0xFFB7791F), fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 6),
              Text(r.comment, style: const TextStyle(fontSize: 13, height: 1.6)),
              const SizedBox(height: 6),
              Text(r.whenText, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
      ]);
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
