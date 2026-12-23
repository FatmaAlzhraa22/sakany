import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/app_repositories.dart';
import '../../data/models/technician.dart';

/// إنشاء بروفايل فني. صاحب البروفايل هو المستخدم المسجّل (ownerId = uid)،
/// والتصنيفات والسعر مطلوبين لأن firestore.rules بتشترطهم في الإنشاء.
class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  static const _categories = [
    ('plumbing', 'سباكة'),
    ('electricity', 'كهرباء'),
    ('carpentry', 'نجارة'),
  ];

  final _name = TextEditingController();
  final _headline = TextEditingController();
  final _skills = TextEditingController();
  final _rate = TextEditingController();
  final _area = TextEditingController();

  final Set<String> _selected = {'plumbing'};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _headline.dispose();
    _skills.dispose();
    _rate.dispose();
    _area.dispose();
    super.dispose();
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final name = _name.text.trim();
    final headline = _headline.text.trim();
    final rate = double.tryParse(_rate.text.trim());

    if (name.isEmpty || headline.isEmpty) {
      _message('اكتب اسمك والوصف القصير اللي هيظهر للعملاء');
      return;
    }
    if (_selected.isEmpty) {
      _message('اختار قسم واحد على الأقل');
      return;
    }
    if (rate == null || rate <= 0) {
      _message('اكتب سعر الساعة بالجنيه');
      return;
    }

    final user = AppRepositories.instance.currentUser;
    final skills = _skills.text
        .split(RegExp(r'[,،]'))
        .map((skill) => skill.trim())
        .where((skill) => skill.isNotEmpty)
        .toList();

    setState(() => _saving = true);
    try {
      await AppRepositories.instance.technicians.createProfile(
        Technician(
          id: '',
          ownerId: user.id,
          name: name,
          headline: headline,
          categoryIds: _selected.toList(),
          skills: skills.isEmpty ? [headline] : skills,
          hourlyRate: rate,
          area: _area.text.trim().isEmpty ? user.address : _area.text.trim(),
          isAvailableToday: true,
        ),
      );

      if (!mounted) return;
      setState(() => _saving = false);
      _message('تم إنشاء بروفايلك كفني');
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _message('مقدرناش ننشئ البروفايل. جرّب تاني.');
      debugPrint('CreateProfileScreen: $error');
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
          'بروفايلي كفني',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Text('خلّي العملاء يعرفوك', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'البيانات دي هي اللي تظهر في قايمة الفنيين',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          AppTextField(label: 'الاسم', hint: 'اسمك الكامل', controller: _name),
          const SizedBox(height: 16),
          AppTextField(
            label: 'وصف قصير',
            hint: 'مثال: سباك خبرة 8 سنين',
            controller: _headline,
          ),
          const SizedBox(height: 16),
          const Text(
            'القسم',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in _categories)
                ChoiceChip(
                  label: Text(category.$2),
                  selected: _selected.contains(category.$1),
                  showCheckmark: false,
                  selectedColor: AppColors.mint,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: _selected.contains(category.$1)
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _selected.contains(category.$1)
                        ? AppColors.primary
                        : AppColors.textMuted,
                  ),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _selected.add(category.$1);
                    } else {
                      _selected.remove(category.$1);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'المهارات',
            hint: 'سباكة، تركيب سخانات (بفاصلة)',
            controller: _skills,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'سعر الساعة (جنيه)',
            hint: '150',
            controller: _rate,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          AppTextField(label: 'المنطقة', hint: 'أسوان', controller: _area),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'إنشاء البروفايل',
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
