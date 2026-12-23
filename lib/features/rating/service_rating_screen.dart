import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/helper_avatar.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/app_repositories.dart';
import '../../data/models/request_model.dart';
import '../../data/models/review_model.dart';
import '../../logic/cubits/review_cubit.dart';

/// شاشة "تقييم المساعدة" (Service Rating)
class ServiceRatingScreen extends StatefulWidget {
  const ServiceRatingScreen({super.key, this.booking});

  /// الحجز المكتمل اللي بنقيّمه. لازم يتعدّى من شاشة "طلباتي"،
  /// لأن القواعد بتسمح بتقييم بيتبني على bookingId مكتمل وبيخص المستخدم نفسه.
  final RequestModel? booking;

  @override
  State<ServiceRatingScreen> createState() => _ServiceRatingScreenState();
}

class _ServiceRatingScreenState extends State<ServiceRatingScreen> {
  static const _ratingLabels = [
    '',
    'سيئة',
    'مقبولة',
    'جيدة',
    'جيدة جداً',
    'ممتازة',
  ];

  static const _tags = [
    'في الموعد',
    'مكان نظيف',
    'تعامل محترم',
    'تواصل ممتاز',
    'سعر مناسب',
    'إتقان في الشغل',
  ];

  static const _tips = ['بدون', '\$2', '\$5', 'مبلغ آخر'];

  final _review = TextEditingController();

  // القيم الافتراضية زي التصميم (5 نجوم وأول 4 مميزات مختارين).
  // لو عايزاها تبدأ فاضية: _rating = 0 و _selectedTags = {}
  int _rating = 5;
  final Set<int> _selectedTags = {0, 1, 2, 3};
  int _tipIndex = 0;
  bool _sending = false;

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  /// التقييم بيتحفظ بس لو معانا حجز مكتمل (شرط القواعد في reviews).
  bool get _canRate =>
      widget.booking != null &&
      widget.booking!.status == BookingStatus.completed;

  Future<void> _submit() async {
    final booking = widget.booking;
    if (booking == null || booking.status != BookingStatus.completed) return;

    setState(() => _sending = true);

    final user = AppRepositories.instance.currentUser;
    final tags = (_selectedTags.toList()..sort())
        .map((index) => _tags[index])
        .toList();
    final comment = <String>[
      if (tags.isNotEmpty) tags.join('، '),
      if (_review.text.trim().isNotEmpty) _review.text.trim(),
    ].join(' — ');

    // الحقول اللي القواعد بتتحقق منها: userId بتاع صاحب الحجز،
    // rating من 1 لـ5، وbookingId لحجز مكتمل بيخصه.
    final review = ReviewModel(
      id: '',
      technicianId: booking.technicianId,
      bookingId: booking.id,
      userId: user.id,
      userName: user.name,
      rating: _rating.toDouble(),
      comment: comment,
    );

    final cubit = context.read<ReviewCubit>();
    await cubit.addReview(review);
    if (!mounted) return;
    setState(() => _sending = false);

    final failed = cubit.state is ReviewError;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failed
            ? 'مقدرناش نحفظ التقييم. جرّبي تاني.'
            : 'شكراً على تقييمك'),
      ),
    );
    if (!failed) context.go('/requests');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const AppTopBar(title: 'تقييم المساعدة'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSummary(textTheme),
          const SizedBox(height: 12),
          _buildStars(textTheme),
          const SizedBox(height: 12),
          _buildTags(textTheme),
          const SizedBox(height: 12),
          _buildReview(textTheme),
          const SizedBox(height: 12),
          _buildTip(textTheme),
          const SizedBox(height: 8),
        ],
      ),
      bottomNavigationBar: Container(
        color: AppColors.cream,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: 'إرسال التقييم',
                icon: Icons.send_rounded,
                iconAtEnd: true,
                loading: _sending,
                onPressed: _canRate ? _submit : null,
              ),
              if (!_canRate)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'التقييم بيتفتح من طلب مكتمل في "طلباتي". مفيش طلب مكتمل لتقييمه دلوقتي.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              TextButton(
                onPressed: () => context.go('/requests'),
                child: const Text('تخطي الآن',
                    style: TextStyle(
                        fontSize: 12.5, color: AppColors.textMuted)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────── ملخص الطلب المكتمل ─────────
  Widget _buildSummary(TextTheme textTheme) {
    final booking = widget.booking;
    final technicianName =
        (booking == null || booking.technicianName.isEmpty)
            ? 'الفني'
            : booking.technicianName;
    final serviceLine = booking == null
        ? ''
        : [
            if (booking.categoryName.isNotEmpty) booking.categoryName,
            if (booking.serviceType.isNotEmpty) booking.serviceType,
          ].join(' • ');
    final price = (booking?.estimatedPrice ?? 0).round();
    final reference = booking?.id ?? '';

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              HelperAvatar(radius: 26, imageAsset: booking?.technicianPhotoUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(technicianName, style: textTheme.titleMedium),
                    if (serviceLine.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(serviceLine, style: textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('\$$price.00',
                      style: textTheme.titleMedium
                          ?.copyWith(color: AppColors.primary)),
                  Text('إجمالي', style: textTheme.bodySmall),
                ],
              ),
            ],
          ),
          const Divider(height: 24, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusPill(
                label: _canRate ? 'اكتملت' : 'مش مكتمل',
                icon: _canRate
                    ? Icons.check_circle_outline_rounded
                    : Icons.schedule_rounded,
              ),
              if (reference.isNotEmpty)
                Text(
                  'طلب رقم #${reference.length > 8 ? reference.substring(0, 8) : reference}',
                  style: textTheme.bodySmall,
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────── النجوم ─────────
  Widget _buildStars(TextTheme textTheme) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        children: [
          StatusPill(
            label: widget.booking?.categoryName.isNotEmpty ?? false
                ? 'مساعدة ${widget.booking!.categoryName}'
                : 'تقييم المساعدة',
          ),
          const SizedBox(height: 12),
          Text('كانت تجربتك إزاي؟', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'تقييمك بيساعد الجيران في اختيار المساعد المناسب',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                GestureDetector(
                  onTap: () => setState(() => _rating = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      i <= _rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 40,
                      color: i <= _rating ? AppColors.primary : AppColors.sage,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _rating == 0
                ? 'اضغط على النجوم للتقييم'
                : '${_ratingLabels[_rating]} ($_rating / 5)',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // ───────── إيه اللي عجبك ─────────
  Widget _buildTags(TextTheme textTheme) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('إيه اللي عجبك في المساعدة؟',
                  style: textTheme.titleMedium?.copyWith(fontSize: 14.5)),
              const Spacer(),
              Text('اختيار متعدد',
                  style: textTheme.bodySmall?.copyWith(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _tags.length; i++)
                _TagChip(
                  label: _tags[i],
                  selected: _selectedTags.contains(i),
                  onTap: () => setState(() {
                    if (!_selectedTags.add(i)) _selectedTags.remove(i);
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────── اكتب رأيك ─────────
  Widget _buildReview(TextTheme textTheme) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('اكتب رأيك',
                  style: textTheme.titleMedium?.copyWith(fontSize: 14.5)),
              const SizedBox(width: 6),
              Text('(اختياري)',
                  style: textTheme.bodySmall?.copyWith(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _review,
            minLines: 3,
            maxLines: 5,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'احكي تجربتك مع طارق...',
            ),
            buildCounter: (context,
                    {required currentLength,
                    required isFocused,
                    required maxLength}) =>
                Text('$currentLength / $maxLength حرف',
                    style: textTheme.bodySmall),
          ),
        ],
      ),
    );
  }

  // ───────── بقشيش ─────────
  Widget _buildTip(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تحب تشكر طارق بمبلغ إضافي؟', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('المبلغ الإضافي بيروح بالكامل لطارق',
              style: textTheme.bodySmall),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < _tips.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _TipOption(
                    label: _tips[i],
                    selected: i == _tipIndex,
                    // TODO: لو اختارت "مبلغ آخر" افتحي Dialog لإدخال رقم
                    onTap: () => setState(() => _tipIndex = i),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.mint : AppColors.cream,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check_rounded,
                  size: 14, color: AppColors.primary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primary : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipOption extends StatelessWidget {
  const _TipOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.cream,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
