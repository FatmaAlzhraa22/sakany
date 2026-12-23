import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/app_repositories.dart';
import '../../data/models/delivery_request.dart';

/// طلب توصيل جديد. بيتكتب في deliveryRequests بحالة pending،
/// وده اللي firestore.rules بتسمح بيه (userId == uid و status = pending).
class NewDeliveryScreen extends StatefulWidget {
  const NewDeliveryScreen({super.key});

  @override
  State<NewDeliveryScreen> createState() => _NewDeliveryScreenState();
}

class _NewDeliveryScreenState extends State<NewDeliveryScreen> {
  final _item = TextEditingController();
  final _pickup = TextEditingController();
  final _dropoff = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  final _fee = TextEditingController();

  bool _sending = false;

  @override
  void dispose() {
    _item.dispose();
    _pickup.dispose();
    _dropoff.dispose();
    _phone.dispose();
    _notes.dispose();
    _fee.dispose();
    super.dispose();
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();

    if (_item.text.trim().isEmpty ||
        _pickup.text.trim().isEmpty ||
        _dropoff.text.trim().isEmpty) {
      _message('اكتب الحاجة اللي عايز تنقلها، ومن فين وفين');
      return;
    }

    final fee = double.tryParse(_fee.text.trim()) ?? 0;

    setState(() => _sending = true);
    try {
      final repositories = AppRepositories.instance;
      final user = repositories.currentUser;

      await repositories.deliveries.createDelivery(
        DeliveryRequest(
          id: '',
          userId: user.id,
          requesterName: user.name,
          itemDescription: _item.text.trim(),
          pickupAddress: _pickup.text.trim(),
          dropoffAddress: _dropoff.text.trim(),
          contactPhone: _phone.text.trim().isEmpty
              ? user.phone
              : _phone.text.trim(),
          notes: _notes.text.trim(),
          fee: fee < 0 ? 0 : fee,
          status: DeliveryStatus.pending,
        ),
      );

      if (!mounted) return;
      setState(() => _sending = false);
      _message('تم إرسال طلب التوصيل');
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      _message('مقدرناش نرسل الطلب. جرّب تاني.');
      debugPrint('NewDeliveryScreen: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        surfaceTintColor: AppColors.cream,
        title: const Text(
          'طلب توصيل',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Text('محتاج تنقل إيه؟', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'اكتب تفاصيل الحاجة وعنوان الاستلام والتسليم',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          AppTextField(
            label: 'الحاجة المطلوب توصيلها',
            hint: 'مثال: قطعة غيار سخان',
            controller: _item,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'عنوان الاستلام',
            hint: 'من فين؟',
            controller: _pickup,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'عنوان التسليم',
            hint: 'فين؟',
            controller: _dropoff,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'رقم الموبايل',
            hint: '01xxxxxxxxx',
            controller: _phone,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'السعر المقترح (جنيه)',
            hint: 'اتركه فاضي لو مش متأكد',
            controller: _fee,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'ملاحظات',
            hint: 'أي تفاصيل تانية (اختياري)',
            controller: _notes,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'إرسال الطلب',
            icon: Icons.send_rounded,
            loading: _sending,
            onPressed: _send,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
