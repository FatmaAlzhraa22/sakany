import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/app_repositories.dart';
import '../../data/models/delivery_request.dart';
import 'delivery_details_screen.dart';
import 'new_delivery_screen.dart';

/// قائمة طلبات التوصيل بتاعة المستخدم الحالي.
/// البيانات من DeliveryRepository (Firestore أو محلي).
class DeliveryListScreen extends StatefulWidget {
  const DeliveryListScreen({super.key});

  @override
  State<DeliveryListScreen> createState() => _DeliveryListScreenState();
}

class _DeliveryListScreenState extends State<DeliveryListScreen> {
  late final Stream<List<DeliveryRequest>> _deliveries = AppRepositories
      .instance.deliveries
      .watchMyDeliveries(AppRepositories.instance.currentUser.id);

  int _filter = 0;

  static const _filters = [
    'الكل',
    'قيد الانتظار',
    'مقبول',
    'تم الاستلام',
    'تم التوصيل',
  ];

  DeliveryStatus? get _statusFilter => switch (_filter) {
        1 => DeliveryStatus.pending,
        2 => DeliveryStatus.accepted,
        3 => DeliveryStatus.pickedUp,
        4 => DeliveryStatus.delivered,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const AppTopBar(title: 'قسم التوصيل'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const NewDeliveryScreen()),
          );
          if (created == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('طلبك ظهر في القايمة'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('طلب توصيل'),
      ),
      body: StreamBuilder<List<DeliveryRequest>>(
        stream: _deliveries,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _placeholder(
              textTheme,
              'مقدرناش نحمّل طلبات التوصيل',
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

          final status = _statusFilter;
          final items = status == null
              ? snapshot.data!
              : snapshot.data!
                  .where((delivery) => delivery.status == status)
                  .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('طلبات التوصيل', style: textTheme.headlineMedium),
                  Text('${items.length} طلبات', style: textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final selected = index == _filter;
                    return ChoiceChip(
                      label: Text(_filters[index]),
                      selected: selected,
                      onSelected: (_) => setState(() => _filter = index),
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.border),
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        color: selected ? Colors.white : AppColors.textDark,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text('مفيش طلبات توصيل هنا', style: textTheme.bodySmall),
                  ),
                )
              else
                for (final delivery in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _DeliveryCard(
                      delivery: delivery,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeliveryDetailsScreen(delivery: delivery),
                        ),
                      ),
                    ),
                  ),
            ],
          );
        },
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

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.delivery, required this.onTap});

  final DeliveryRequest delivery;
  final VoidCallback onTap;

  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  String get _when {
    final date = delivery.scheduledAt;
    if (date == null) return 'من غير موعد محدد';
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final period = date.hour < 12 ? 'ص' : 'م';
    return '${date.day} ${_months[date.month - 1]}، $hour $period';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (bg, fg) = switch (delivery.status) {
      DeliveryStatus.pending => (AppColors.sand, AppColors.warning),
      DeliveryStatus.accepted => (AppColors.mint, AppColors.success),
      DeliveryStatus.pickedUp => (AppColors.mint, AppColors.success),
      DeliveryStatus.delivered => (AppColors.mint, AppColors.textMuted),
      DeliveryStatus.cancelled => (AppColors.sand, AppColors.error),
    };

    return AppCard(
      onTap: onTap,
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
                label: delivery.status.label,
                background: bg,
                foreground: fg,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(delivery.itemDescription, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.trip_origin, size: 14, color: AppColors.primary),
            const SizedBox(width: 6),
            Expanded(child: Text(delivery.pickupAddress, style: textTheme.bodySmall)),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.place_outlined, size: 14, color: AppColors.error),
            const SizedBox(width: 6),
            Expanded(child: Text(delivery.dropoffAddress, style: textTheme.bodySmall)),
          ]),
          const Divider(height: 24, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_when, style: textTheme.bodySmall),
              Text('\$${delivery.fee.round()}',
                  style: textTheme.titleMedium
                      ?.copyWith(color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('${delivery.itemCount} قطعة',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ),
          ),
        ],
      ),
    );
  }
}
