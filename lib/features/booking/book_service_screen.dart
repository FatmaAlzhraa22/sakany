import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/helper_avatar.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/app_repositories.dart';
import '../../data/models/request_model.dart';
import '../../data/models/technician.dart';

const _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// شاشة "طلب خدمة" (Book a Service)
/// بتستقبل الفني المختار من الشاشة اللي قبلها، أو بتجيب أول فني
/// من TechnicianRepository لو اتفتحت من غير اختيار.
class BookServiceScreen extends StatefulWidget {
  const BookServiceScreen({super.key, this.technician, this.categoryName = ''});

  final Technician? technician;
  final String categoryName;

  @override
  State<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends State<BookServiceScreen> {
  static const _times = ['10:00 ص', '12:00 م', '2:00 م', '4:00 م', '7:00 م', '9:00 م'];

  final _description = TextEditingController();
  final _photos = <int>[];
  int _photoSeq = 0;
  late final List<DateTime> _days;
  int _dayIndex = 0;
  int _timeIndex = 2;
  bool _sending = false;
  Technician? _technician;
  bool _loadingTechnician = false;

  String get _address {
    final address = AppRepositories.instance.currentUser.address;
    return address.isEmpty ? 'حدد عنوان الخدمة من الملف الشخصي' : address;
  }

  double get _hourlyRate => _technician?.hourlyRate ?? 0;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _days = List.generate(
        4, (i) => DateTime(today.year, today.month, today.day + i));
    _technician = widget.technician;
    if (_technician == null) {
      _loadTechnician();
    }
  }

  Future<void> _loadTechnician() async {
    setState(() => _loadingTechnician = true);
    try {
      final list = await AppRepositories.instance.technicians.getTechnicians();
      if (!mounted) return;
      setState(() {
        _technician = list.isEmpty ? null : list.first;
        _loadingTechnician = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadingTechnician = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('مقدرناش نحمّل الفنيين: $error')),
      );
    }
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  String _dayLabel(int i) {
    if (i == 0) return 'اليوم';
    if (i == 1) return 'غداً';
    return _weekdays[_days[i].weekday - 1];
  }

  String _dateLabel(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  void _addPhoto() {
    // TODO: اربطي هنا بـ image_picker لاختيار صورة حقيقية
    setState(() => _photos.add(_photoSeq++));
  }

  Future<void> _send() async {
    if (_description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب وصف المشكلة الأول')),
      );
      return;
    }
    final technician = _technician;
    if (technician == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختار فني الأول')),
      );
      return;
    }

    final repositories = AppRepositories.instance;
    final user = repositories.currentUser;
    final day = _days[_dayIndex];
    final slot = _times[_timeIndex];

    setState(() => _sending = true);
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
          serviceType: technician.skills.isEmpty ? 'خدمة' : technician.skills.first,
          description: _description.text.trim(),
          address: _address,
          timeSlot: slot,
          estimatedPrice: technician.hourlyRate,
          scheduledDate: day,
        ),
      );
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال طلبك')),
      );
      context.go('/requests');
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('مقدرناش نرسل الطلب: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const AppTopBar(title: 'طلب خدمة'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHelperCard(textTheme),
          const SizedBox(height: 12),
          _buildProblemCard(),
          const SizedBox(height: 12),
          _buildAddressCard(textTheme),
          const SizedBox(height: 12),
          _buildScheduleCard(),
          const SizedBox(height: 12),
          _buildSummary(textTheme),
          const SizedBox(height: 8),
        ],
      ),
      bottomNavigationBar: Container(
        color: AppColors.cream,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: SafeArea(
          top: false,
          child: PrimaryButton(
            label: 'إرسال الطلب',
            icon: Icons.arrow_forward_rounded,
            iconAtEnd: true,
            loading: _sending,
            onPressed: _send,
          ),
        ),
      ),
    );
  }

  // ───────── كارت المساعد ─────────
  Widget _buildHelperCard(TextTheme textTheme) {
    final technician = _technician;
    if (technician == null) {
      return AppCard(
        child: SizedBox(
          height: 88,
          child: Center(
            child: _loadingTechnician
                ? const CircularProgressIndicator(color: AppColors.primary)
                : const Text('مفيش فني متاح دلوقتي'),
          ),
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                label: widget.categoryName.isEmpty ? 'خدمة' : widget.categoryName,
                icon: Icons.handyman_outlined,
              ),
              const Spacer(),
              Text('\$${technician.hourlyRate.round()} / ساعة',
                  style: textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              HelperAvatar(radius: 28, imageAsset: technician.photoUrl, online: technician.isAvailableToday),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(technician.name, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(technician.headline, style: textTheme.bodySmall),
                        RatingBadge(rating: technician.rating, count: technician.reviewsCount),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────── وصف المشكلة + الصور ─────────
  Widget _buildProblemCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('وصف المشكلة'),
          const SizedBox(height: 10),
          TextField(
            controller: _description,
            minLines: 3,
            maxLines: 5,
            maxLength: 300,
            decoration: const InputDecoration(
              hintText: 'اشرح المشكلة بالتفصيل، مثلاً: في تسريب مياه تحت الحوض...',
            ),
          ),
          const SizedBox(height: 10),
          const _SectionTitle('إرفاق صور (اختياري)'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _photos.length >= 3 ? null : _addPhoto,
                  child: Container(
                    height: 64,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.mint,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_a_photo_outlined,
                            color: AppColors.primary, size: 20),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'اضغط لإضافة صورة للمشكلة',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 12.5, color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              for (final id in _photos) ...[
                const SizedBox(width: 10),
                _PhotoThumb(onRemove: () => setState(() => _photos.remove(id))),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ───────── العنوان ─────────
  Widget _buildAddressCard(TextTheme textTheme) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('عنوان الخدمة'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(_address, style: textTheme.bodyMedium)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────── اليوم والوقت ─────────
  Widget _buildScheduleCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('اختر اليوم'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < _days.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _OptionTile(
                    label: _dayLabel(i),
                    sublabel: _dateLabel(_days[i]),
                    selected: i == _dayIndex,
                    onTap: () => setState(() => _dayIndex = i),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          const _SectionTitle('الوقت المتاح'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.4,
            children: [
              for (var i = 0; i < _times.length; i++)
                _OptionTile(
                  label: _times[i],
                  selected: i == _timeIndex,
                  onTap: () => setState(() => _timeIndex = i),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────── ملخص الطلب ─────────
  Widget _buildSummary(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ملخص الطلب', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          const _SummaryRow(label: 'الخدمة', value: 'خدمة منزلية'),
          const SizedBox(height: 8),
          _SummaryRow(
            label: 'الموعد',
            value: '${_dayLabel(_dayIndex)} ${_times[_timeIndex]}',
          ),
          const Divider(height: 24, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('التكلفة التقديرية', style: textTheme.titleMedium),
              Text('\$${_hourlyRate.round()} / ساعة',
                  style:
                      textTheme.titleLarge?.copyWith(color: AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark));
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textTheme.bodySmall),
        Text(value,
            style:
                textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// مربع اختيار (يوم أو وقت)
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    this.sublabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String? sublabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.mint,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textDark,
              ),
            ),
            if (sublabel != null)
              Text(
                sublabel!,
                style: TextStyle(
                  fontSize: 10.5,
                  color: selected ? Colors.white70 : AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.onRemove});

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // TODO: لما تربطي image_picker اعرضي الصورة المختارة (Image.file) بدل دي
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: Image.asset(
            'assets/images/sink_leak.webp',
            width: 64,
            height: 64,
            fit: BoxFit.cover,
          ),
        ),
        PositionedDirectional(
          top: -4,
          end: -4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                  color: AppColors.primary, shape: BoxShape.circle),
              child: const Icon(Icons.close, size: 13, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
