import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/helper_avatar.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/app_repositories.dart';
import '../../data/models/request_model.dart';
import '../../logic/cubits/request_cubit.dart';
import '../delivery/delivery_list_screen.dart';
import '../my_apartments_screen.dart';
import '../provider/technician_requests_screen.dart';
import '../../data/models/user_model.dart';

enum _StepState { done, upcoming, waiting }

/// شاشة "طلباتي" (My Requests) — بتتعرض جوه الـShellRoute فالـ bottom nav ظاهر.
/// الحجوزات بتيجي من BookingRepository (Firestore أو محلي).
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  static const _filters = ['الكل', 'قيد الانتظار', 'مقبول', 'مكتمل'];

  late final Stream<List<RequestModel>> _bookings = AppRepositories
      .instance.bookings
      .watchMyBookings(AppRepositories.instance.currentUser.id);

  int _filter = 0;

  List<RequestModel> _visible(List<RequestModel> bookings) {
    final status = switch (_filter) {
      1 => BookingStatus.pending,
      2 => BookingStatus.accepted,
      3 => BookingStatus.completed,
      _ => null,
    };
    if (status == null) return bookings;
    return bookings.where((booking) => booking.status == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        AppTopBar(
          title: 'طلباتي',
          showBack: false,
          leading: const _LogoBox(),
          actions: [
            // TODO: اربطي الإشعارات والبروفايل
            CircleIconButton(
                icon: Icons.notifications_none_rounded,
                badge: true,
                onTap: () {}),
            CircleIconButton(
                icon: Icons.person_outline_rounded, onTap: () {}),
          ],
        ),
        Expanded(
          child: StreamBuilder<List<RequestModel>>(
            stream: _bookings,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _placeholder(
                  textTheme,
                  'مقدرناش نحمّل طلباتك',
                  'لو دي أول مرة، قاعدة البيانات ممكن تكون محتاجة فهرس (index) '
                  'للطلب ده. افتح الـConsole وهتلاقي لينك جاهز لإنشائه.',
                  details: snapshot.error.toString(),
                );
              }
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              final visible = _visible(snapshot.data!);

              return ListView(
                // 100 تحت عشان الـ bottom nav العايم
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('طلباتي', style: textTheme.headlineMedium),
                      Text('${visible.length} طلبات', style: textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // منطقة المستخدم: إعلاناته لو صاحب عقار، وشغله لو فني.
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _entry(
                        icon: Icons.home_work_outlined,
                        label: 'إعلاناتي',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyApartmentsScreen(),
                          ),
                        ),
                      ),
                      if (AppRepositories.instance.currentUser.role ==
                          UserRole.technician)
                        _entry(
                          icon: Icons.handyman_outlined,
                          label: 'شغل الفني',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const TechnicianRequestsScreen(),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(height: 12),
                  _DeliveryEntry(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DeliveryListScreen()),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _FilterTabs(
                    labels: _filters,
                    selected: _filter,
                    onChanged: (i) => setState(() => _filter = i),
                  ),
                  const SizedBox(height: 16),
                  if (visible.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('مفيش طلبات هنا', style: textTheme.bodySmall),
                      ),
                    )
                  else
                    for (final r in visible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _RequestCard(booking: r),
                      ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _entry({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.primary),
      label: Text(label),
      onPressed: onTap,
      backgroundColor: Colors.white,
      side: const BorderSide(color: AppColors.border),
      labelStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _placeholder(
    TextTheme textTheme,
    String title,
    String body, {
    String? details,
  }) =>
      Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_rounded, color: AppColors.textMuted, size: 34),
            const SizedBox(height: 10),
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(body, textAlign: TextAlign.center, style: textTheme.bodySmall),
            if (details != null) ...[
              const SizedBox(height: 12),
              SelectableText(
                details,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ]),
        ),
      );
}

/// مدخل قسم التوصيل من شاشة طلباتي.
class _DeliveryEntry extends StatelessWidget {
  const _DeliveryEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: const Icon(Icons.delivery_dining_outlined,
                color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('قسم التوصيل', style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text('طلبات التوصيل وحالتها', style: textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

class _LogoBox extends StatelessWidget {
  const _LogoBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: const Icon(Icons.home_work_outlined,
          size: 22, color: AppColors.primary),
    );
  }
}

// ───────── تابات الفلترة ─────────
class _FilterTabs extends StatelessWidget {
  const _FilterTabs({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: i == selected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────── كارت الطلب ─────────
class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.booking});

  final RequestModel booking;

  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  IconData get _categoryIcon => switch (booking.categoryId) {
        'plumbing' => Icons.plumbing_rounded,
        'electricity' => Icons.bolt_rounded,
        'carpentry' => Icons.carpenter_rounded,
        'delivery' => Icons.delivery_dining_outlined,
        _ => Icons.handyman_outlined,
      };

  String get _whenText {
    final date = booking.scheduledDate;
    if (date == null) return booking.timeSlot;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = day.difference(today).inDays;
    final label = switch (diff) {
      0 => 'اليوم',
      1 => 'غداً',
      -1 => 'أمس',
      _ => '${date.day} ${_months[date.month - 1]}',
    };
    return booking.timeSlot.isEmpty ? label : '$label، ${booking.timeSlot}';
  }

  List<(String, _StepState)> get _steps {
    final status = booking.status;
    if (status == BookingStatus.cancelled) {
      return [
        ('تم الإرسال', _StepState.done),
        ('ملغي', _StepState.done),
      ];
    }
    return [
      ('تم الإرسال', _StepState.done),
      ('تم القبول',
          status == BookingStatus.pending ? _StepState.waiting : _StepState.done),
      ('في الطريق', switch (status) {
        BookingStatus.pending || BookingStatus.accepted => _StepState.upcoming,
        BookingStatus.onTheWay => _StepState.waiting,
        _ => _StepState.done,
      }),
      ('مكتمل', status == BookingStatus.completed
          ? _StepState.done
          : _StepState.upcoming),
    ];
  }

  /// إلغاء الحجز (FR-12): المستخدم بيلغي طلبه هو بس، والقواعد بتسمح
  /// بتغيير الحالة لـcancelled من غير ما userId أو technicianId يتغيّروا.
  Future<void> _cancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تلغي الطلب؟'),
        content: const Text(
            'الطلب هيتلغي والفني مش هيكمّل. مش هينفع ترجّعي الطلب تاني.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('رجوع'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('إلغاء الطلب',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final cubit = context.read<RequestCubit>();
    final messenger = ScaffoldMessenger.of(context);
    await cubit.deleteRequest(booking.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          cubit.state is RequestError
              ? 'مقدرناش نلغي الطلب. جرّبي تاني.'
              : 'تم إلغاء الطلب',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final b = booking;

    final (statusLabel, statusBg, statusFg) = switch (b.status) {
      BookingStatus.pending => ('قيد الانتظار', AppColors.sand, AppColors.warning),
      BookingStatus.accepted => ('مقبول', AppColors.mint, AppColors.success),
      BookingStatus.onTheWay => ('في الطريق', AppColors.mint, AppColors.success),
      BookingStatus.completed => ('مكتمل', AppColors.mint, AppColors.textMuted),
      BookingStatus.cancelled => ('ملغي', AppColors.sand, AppColors.error),
    };

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              StatusPill(
                label: b.categoryName.isEmpty ? 'خدمة' : b.categoryName,
                icon: _categoryIcon,
              ),
              const Spacer(),
              StatusPill(
                label: statusLabel,
                background: statusBg,
                foreground: statusFg,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              HelperAvatar(radius: 26, imageAsset: b.technicianPhotoUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.technicianName, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(_whenText, style: textTheme.bodySmall),
                  ],
                ),
              ),
              Text('\$${b.estimatedPrice.round()}',
                  style: textTheme.titleMedium
                      ?.copyWith(color: AppColors.primary)),
            ],
          ),
          const Divider(height: 24, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final s in _steps) _StepLabel(label: s.$1, state: s.$2),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'عرض التفاصيل',
            icon: Icons.arrow_forward_rounded,
            iconAtEnd: true,
            // المكتمل يفتح التقييم (وبنمرّر الحجز معاه عشان التقييم يتحفظ)،
            // والباقي بيفتح المحادثة.
            onPressed: () => context.push(
              b.status == BookingStatus.completed ? '/rate' : '/chat',
              extra: b,
            ),
          ),
          // الإلغاء متاح طول ما الطلب لسه قيد الانتظار.
          if (b.status == BookingStatus.pending) ...[
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () => _cancel(context),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('إلغاء الطلب'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
                textStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepLabel extends StatelessWidget {
  const _StepLabel({required this.label, required this.state});

  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (state) {
      _StepState.done => (Icons.check_circle_rounded, AppColors.primary),
      _StepState.upcoming => (
          Icons.radio_button_unchecked_rounded,
          AppColors.textMuted
        ),
      _StepState.waiting => (Icons.schedule_rounded, AppColors.warning),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
      ],
    );
  }
}
