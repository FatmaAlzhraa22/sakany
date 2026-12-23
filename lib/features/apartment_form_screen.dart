import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/primary_button.dart';
import '../data/app_repositories.dart';
import '../data/models/apartment_model.dart';
import '../data/repositories/apartment_repository.dart';

/// إضافة أو تعديل إعلان شقة. صاحب الإعلان هو المستخدم المسجّل،
/// وده اللي firestore.rules بتشترطه (ownerId == uid).
class ApartmentFormScreen extends StatefulWidget {
  const ApartmentFormScreen({super.key, this.apartment});

  /// لو مش null يبقى تعديل، وغير كده إضافة جديدة.
  final ApartmentModel? apartment;

  @override
  State<ApartmentFormScreen> createState() => _ApartmentFormScreenState();
}

class _ApartmentFormScreenState extends State<ApartmentFormScreen> {
  late final ApartmentModel? _original = widget.apartment;

  late final TextEditingController _title =
      TextEditingController(text: _original?.title ?? '');
  late final TextEditingController _description =
      TextEditingController(text: _original?.description ?? '');
  late final TextEditingController _city =
      TextEditingController(text: _original?.city ?? '');
  late final TextEditingController _address =
      TextEditingController(text: _original?.address ?? '');
  late final TextEditingController _price = TextEditingController(
    text: _original == null || _original.price == 0
        ? ''
        : _original.price.toStringAsFixed(0),
  );
  late final TextEditingController _bedrooms = TextEditingController(
    text: _original == null || _original.bedrooms == 0
        ? ''
        : _original.bedrooms.toString(),
  );
  late final TextEditingController _bathrooms = TextEditingController(
    text: _original == null || _original.bathrooms == 0
        ? ''
        : _original.bathrooms.toString(),
  );

  late bool _available = _original?.isAvailable ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _city.dispose();
    _address.dispose();
    _price.dispose();
    _bedrooms.dispose();
    _bathrooms.dispose();
    super.dispose();
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    if (_title.text.trim().isEmpty ||
        _city.text.trim().isEmpty ||
        _price.text.trim().isEmpty) {
      _message('اكتب عنوان الشقة والمدينة والسعر');
      return;
    }

    final price = double.tryParse(_price.text.trim());
    if (price == null || price < 0) {
      _message('السعر لازم يكون رقم صحيح');
      return;
    }

    final user = AppRepositories.instance.currentUser;
    final repository = context.read<ApartmentRepository>();
    final editing = _original != null;

    final apartment = ApartmentModel(
      id: _original?.id ?? '',
      ownerId: _original?.ownerId ?? user.id,
      title: _title.text.trim(),
      description: _description.text.trim(),
      address: _address.text.trim(),
      city: _city.text.trim(),
      price: price,
      bedrooms: int.tryParse(_bedrooms.text.trim()) ?? 0,
      bathrooms: int.tryParse(_bathrooms.text.trim()) ?? 0,
      images: _original?.images ?? const <String>[],
      isAvailable: _available,
      createdAt: _original?.createdAt,
    );

    setState(() => _saving = true);
    try {
      if (editing) {
        await repository.updateApartment(apartment);
      } else {
        await repository.addApartment(apartment);
      }
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _message('مقدرناش نحفظ الإعلان. جرّب تاني.');
      debugPrint('ApartmentFormScreen: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final editing = _original != null;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        surfaceTintColor: AppColors.cream,
        title: Text(
          editing ? 'تعديل الإعلان' : 'إعلان شقة جديدة',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Text(
            editing ? 'عدّل بيانات الشقة' : 'اكتب بيانات الشقة اللي عايز تعرضها',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          AppTextField(
            label: 'عنوان الإعلان',
            hint: 'مثال: شقة عصرية بتصميم أنيق',
            controller: _title,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'الوصف',
            hint: 'تفاصيل الشقة والمساحة',
            controller: _description,
          ),
          const SizedBox(height: 16),
          AppTextField(label: 'المدينة', hint: 'أسوان', controller: _city),
          const SizedBox(height: 16),
          AppTextField(
            label: 'العنوان',
            hint: 'اسم الشارع أو المنطقة',
            controller: _address,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'السعر في الشهر (جنيه)',
            hint: '5000',
            controller: _price,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'عدد الغرف',
                  hint: '3',
                  controller: _bedrooms,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  label: 'عدد الحمامات',
                  hint: '2',
                  controller: _bathrooms,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: AppColors.primary,
            title: const Text(
              'متاحة للإيجار',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            value: _available,
            onChanged: (value) => setState(() => _available = value),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: editing ? 'حفظ التعديل' : 'نشر الإعلان',
            icon: Icons.check_rounded,
            loading: _saving,
            onPressed: _save,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
