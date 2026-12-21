import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/app_repositories.dart';
import '../../data/models/delivery_request.dart';

/// تفاصيل وحالة طلب توصيل، مع إمكانية إلغاء الطلب وهو لسه قيد الانتظار.
class DeliveryDetailsScreen extends StatefulWidget {
  const DeliveryDetailsScreen({super.key, required this.delivery});

  final DeliveryRequest delivery;

  @override
  State<DeliveryDetailsScreen> createState() => _DeliveryDetailsScreenState();
}

class _DeliveryDetailsScreenState extends State<DeliveryDetailsScreen> {
  late DeliveryRequest _delivery = widget.delivery;
  bool _busy = false;

  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  static const _steps = ['تم الإرسال', 'تم القبول', 'تم الاستلام', 'تم التوصيل'];

  String get _schedule {
    final date = _delivery.scheduledAt;
    if (date == null) return 'من غير موعد محدد';
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final period = date.hour < 12 ? 'ص' : 'م';
    return '${date.day} ${_months[date.month - 1]}، $hour $period';
  }

  Future<void> _cancel() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الطلب؟'),
        content: const Text('الطلب هيتلغي ومش هيتنفذ.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await AppRepositories.instance.deliveries.cancelDelivery(_delivery.id);
      if (!mounted) return;
      setState(() {
        _delivery = _delivery.copyWith(status: DeliveryStatus.cancelled);
        _busy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إلغاء طلب التوصيل'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('مقدرناش نلغي الطلب: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 108,
              child: Text(label,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            ),
            Expanded(
              child: Text(value,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final status = _delivery.status;

    return Scaffold(
      appBar: const AppTopBar(title: 'تفاصيل التوصيل'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const StatusPill(
                      label: 'توصيل',
                      icon: Icons.delivery_dining_outlined,
                    ),
                    const Spacer(),
                    StatusPill(
                      label: status.label,
                      background: status == DeliveryStatus.cancelled
                          ? AppColors.sand
                          : AppColors.mint,
                      foreground: status == DeliveryStatus.cancelled
                          ? AppColors.error
                          : AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(_delivery.itemDescription, style: textTheme.titleLarge),
                const SizedBox(height: 6),
                Text('رقم الطلب: ${_delivery.id}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('حالة الطلب', style: textTheme.titleMedium),
                const SizedBox(height: 14),
                for (var i = 0; i < _steps.length; i++)
                  _StepRow(
                    label: _steps[i],
                    done: status != DeliveryStatus.cancelled &&
                        i <= status.stepIndex,
                    active: status != DeliveryStatus.cancelled &&
                        i == status.stepIndex,
                    last: i == _steps.length - 1,
                  ),
                if (status == DeliveryStatus.cancelled)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text('الطلب اتلغى.',
                        style: TextStyle(fontSize: 13, color: AppColors.error)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('بيانات التوصيل', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                _row('الأغراض', _delivery.itemDescription),
                _row('عدد القطع', '${_delivery.itemCount}'),
                _row('الاستلام من', _delivery.pickupAddress),
                _row('التوصيل إلى', _delivery.dropoffAddress),
                _row('الموعد', _schedule),
                if (_delivery.contactPhone.isNotEmpty)
                  _row('رقم التواصل', _delivery.contactPhone),
                if (_delivery.technicianName.isNotEmpty)
                  _row('الفني المسؤول', _delivery.technicianName),
                if (_delivery.notes.isNotEmpty) _row('ملاحظات', _delivery.notes),
                const Divider(height: 24, color: AppColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('أجرة التوصيل', style: textTheme.titleMedium),
                    Text('\$${_delivery.fee.round()}',
                        style: textTheme.titleLarge
                            ?.copyWith(color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
          if (status == DeliveryStatus.pending) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: _busy ? null : _cancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : const Text('إلغاء الطلب'),
              ),
            ),
          ],
          if (status == DeliveryStatus.delivered) ...[
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'قيّم الخدمة',
              icon: Icons.star_outline_rounded,
              iconAtEnd: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.done,
    required this.active,
    required this.last,
  });

  final String label;
  final bool done;
  final bool active;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.primary : AppColors.textMuted;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: color,
            ),
            if (!last)
              Container(
                width: 2,
                height: 22,
                color: done ? AppColors.primary : AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
