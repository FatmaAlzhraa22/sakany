import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/helper_avatar.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_pill.dart';

enum _Status { pending, accepted, done }

enum _StepState { done, upcoming, waiting }

class _Request {
  const _Request({
    required this.helper,
    required this.category,
    required this.categoryIcon,
    required this.when,
    required this.price,
    required this.status,
    required this.steps,
  });

  final String helper;
  final String category;
  final IconData categoryIcon;
  final String when;
  final String price;
  final _Status status;
  final List<(String, _StepState)> steps;
}

// TODO: بدّلي الداتا دي بالطلبات الحقيقية من الباك إند
const _requests = <_Request>[
  _Request(
    helper: 'طارق منصور',
    category: 'السباكة',
    categoryIcon: Icons.plumbing_rounded,
    when: 'اليوم، 2:00 م',
    price: '\$35 / ساعة',
    status: _Status.accepted,
    steps: [
      ('تم الإرسال', _StepState.done),
      ('تم القبول', _StepState.done),
      ('في الطريق', _StepState.upcoming),
    ],
  ),
  _Request(
    helper: 'زيد المطيري',
    category: 'الكهرباء',
    categoryIcon: Icons.bolt_rounded,
    when: 'غداً، 11:00 ص',
    price: '\$45 / ساعة',
    status: _Status.pending,
    steps: [
      ('تم الإرسال', _StepState.done),
      ('بانتظار الرد', _StepState.waiting),
      ('مكتمل', _StepState.upcoming),
    ],
  ),
  _Request(
    helper: 'عمر فاروق',
    category: 'التوصيل',
    categoryIcon: Icons.delivery_dining_outlined,
    when: 'أمس، 4:00 م',
    price: '\$12',
    status: _Status.done,
    steps: [
      ('تم الإرسال', _StepState.done),
      ('تم القبول', _StepState.done),
      ('مكتمل', _StepState.done),
    ],
  ),
];

/// شاشة "طلباتي" (My Requests) — بتتعرض جوه الـ ShellRoute فالـ bottom nav ظاهر
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  static const _filters = ['الكل', 'قيد الانتظار', 'مقبول', 'مكتمل'];

  int _filter = 0;

  List<_Request> get _visible {
    final status = switch (_filter) {
      1 => _Status.pending,
      2 => _Status.accepted,
      3 => _Status.done,
      _ => null,
    };
    if (status == null) return _requests;
    return _requests.where((r) => r.status == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final visible = _visible;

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
            CircleIconButton(icon: Icons.person_outline_rounded, onTap: () {}),
          ],
        ),
        Expanded(
          child: ListView(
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
                    child: _RequestCard(request: r),
                  ),
            ],
          ),
        ),
      ],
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
  const _RequestCard({required this.request});

  final _Request request;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final r = request;

    final (statusLabel, statusBg, statusFg) = switch (r.status) {
      _Status.pending => ('قيد الانتظار', AppColors.sand, AppColors.warning),
      _Status.accepted => ('مقبول', AppColors.mint, AppColors.success),
      _Status.done => ('مكتمل', AppColors.mint, AppColors.textMuted),
    };

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              StatusPill(label: r.category, icon: r.categoryIcon),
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
              const HelperAvatar(radius: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.helper, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(r.when, style: textTheme.bodySmall),
                  ],
                ),
              ),
              Text(r.price,
                  style: textTheme.titleMedium
                      ?.copyWith(color: AppColors.primary)),
            ],
          ),
          const Divider(height: 24, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final s in r.steps) _StepLabel(label: s.$1, state: s.$2),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'عرض التفاصيل',
            icon: Icons.arrow_forward_rounded,
            iconAtEnd: true,
            // المكتمل يفتح التقييم، والباقي يفتح المحادثة
            onPressed: () =>
                context.push(r.status == _Status.done ? '/rate' : '/chat'),
          ),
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
