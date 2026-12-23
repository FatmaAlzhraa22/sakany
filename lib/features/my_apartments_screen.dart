import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/widgets/app_image.dart';
import '../core/widgets/app_top_bar.dart';
import '../data/app_repositories.dart';
import '../data/models/apartment_model.dart';
import '../data/repositories/apartment_repository.dart';
import 'apartment_form_screen.dart';

/// إعلاناتي: الشقق اللي المستخدم المسجّل صاحبها، مع إضافة وتعديل وحذف.
/// قواعد Firestore بتسمح بده بالظبط: ownerId == uid في الإنشاء والتعديل والحذف.
class MyApartmentsScreen extends StatefulWidget {
  const MyApartmentsScreen({super.key});

  @override
  State<MyApartmentsScreen> createState() => _MyApartmentsScreenState();
}

class _MyApartmentsScreenState extends State<MyApartmentsScreen> {
  Future<void> _openForm([ApartmentModel? apartment]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ApartmentFormScreen(apartment: apartment),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apartment == null ? 'تم نشر الإعلان' : 'تم حفظ التعديل'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _delete(ApartmentModel apartment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تحذف الإعلان؟'),
        content: Text('«${apartment.title}» هيختفي من قايمة الشقق.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('احذف', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final repository = context.read<ApartmentRepository>();
    final messenger = ScaffoldMessenger.of(context);

    try {
      await repository.deleteApartment(apartment.id);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('تم حذف الإعلان'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('مقدرناش نحذف الإعلان. جرّب تاني.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      debugPrint('MyApartmentsScreen: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ownerId = AppRepositories.instance.currentUser.id;
    final repository = context.read<ApartmentRepository>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: const AppTopBar(title: 'إعلاناتي'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('إعلان جديد'),
      ),
      body: StreamBuilder<List<ApartmentModel>>(
        stream: repository.watchApartmentsByOwner(ownerId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _message(
              'مقدرناش نحمّل إعلاناتك',
              'لو دي أول مرة، قاعدة البيانات ممكن تكون محتاجة فهرس (index).',
              details: snapshot.error.toString(),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final apartments = snapshot.data!;
          if (apartments.isEmpty) {
            return _message(
              'مفيش إعلانات لسه',
              'اضغط «إعلان جديد» واكتب بيانات أول شقة تعرضها.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: apartments.length,
            itemBuilder: (context, index) => _card(apartments[index]),
          );
        },
      ),
    );
  }

  Widget _card(ApartmentModel apartment) {
    final location = [apartment.city, apartment.address]
        .where((part) => part.isNotEmpty)
        .join(' - ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppImage(
            path: apartment.images.isEmpty ? null : apartment.images.first,
            height: 140,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusLg),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  apartment.title.isEmpty ? 'شقة للايجار' : apartment.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  location.isEmpty ? 'أسوان' : location,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${apartment.price.toStringAsFixed(0)} جنيه / شهر',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      apartment.isAvailable ? 'متاحة' : 'مش متاحة',
                      style: TextStyle(
                        fontSize: 12,
                        color: apartment.isAvailable
                            ? AppColors.success
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _openForm(apartment),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('تعديل'),
                    ),
                    TextButton.icon(
                      onPressed: () => _delete(apartment),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('حذف'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _message(String title, String body, {String? details}) => Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.home_work_outlined,
                color: AppColors.textMuted,
                size: 40,
              ),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              if (details != null) ...[
                const SizedBox(height: 12),
                SelectableText(
                  details,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}
