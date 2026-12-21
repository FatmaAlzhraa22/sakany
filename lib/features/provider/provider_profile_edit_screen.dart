import 'package:flutter/material.dart';

import '../../data/app_repositories.dart';
import '../../data/models/technician.dart';
import '../../shared/help_common.dart';

/// شاشة الفني بيعدّل فيها بروفايله: النبذة، الخدمات، السعر، الصورة، المواعيد.
/// الحفظ بيروح على TechnicianRepository.updateProfile (Firestore أو محلي).
class ProviderProfileEditScreen extends StatefulWidget {
  const ProviderProfileEditScreen({super.key, required this.technician});

  final Technician technician;

  @override
  State<ProviderProfileEditScreen> createState() =>
      _ProviderProfileEditScreenState();
}

class _ProviderProfileEditScreenState extends State<ProviderProfileEditScreen> {
  static const _days = [
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  late final TextEditingController _headline =
      TextEditingController(text: widget.technician.headline);
  late final TextEditingController _bio =
      TextEditingController(text: widget.technician.bio);
  late final TextEditingController _rate = TextEditingController(
    text: widget.technician.hourlyRate == 0
        ? ''
        : widget.technician.hourlyRate.toStringAsFixed(0),
  );
  late final TextEditingController _photo =
      TextEditingController(text: widget.technician.photoUrl ?? '');
  late final Map<String, TextEditingController> _hours = {
    for (final day in _days)
      day: TextEditingController(text: widget.technician.workingHours[day] ?? ''),
  };
  late final List<String> _skills = List<String>.of(widget.technician.skills);
  late bool _availableToday = widget.technician.isAvailableToday;
  bool _saving = false;

  @override
  void dispose() {
    _headline.dispose();
    _bio.dispose();
    _rate.dispose();
    _photo.dispose();
    for (final controller in _hours.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _addSkill() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خدمة جديدة'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'مثلاً: تركيب سخان'),
          onSubmitted: (text) => Navigator.pop(context, text.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    controller.dispose();
    final skill = value?.trim() ?? '';
    if (skill.isEmpty || _skills.contains(skill)) return;
    setState(() => _skills.add(skill));
  }

  Future<void> _save() async {
    if (_saving) return;
    final rate = double.tryParse(_rate.text.trim().replaceAll(',', '.'));
    if (rate == null || rate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اكتب سعر الساعة بالأرقام'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ضيف خدمة واحدة على الأقل'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final hours = <String, String>{};
    for (final day in _days) {
      final value = _hours[day]!.text.trim();
      if (value.isNotEmpty) hours[day] = value;
    }

    setState(() => _saving = true);
    final updated = widget.technician.copyWith(
      headline: _headline.text.trim().isEmpty
          ? widget.technician.headline
          : _headline.text.trim(),
      bio: _bio.text.trim(),
      skills: _skills,
      hourlyRate: rate,
      photoUrl: _photo.text.trim().isEmpty ? null : _photo.text.trim(),
      workingHours: hours,
      isAvailableToday: _availableToday,
      updatedAt: DateTime.now(),
    );

    try {
      await AppRepositories.instance.technicians.updateProfile(updated);
      if (!mounted) return;
      Navigator.pop(context, updated);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('مقدرناش نحفظ التعديلات: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _section(String title, Widget child, {String? hint}) => Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(hint, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ],
          const SizedBox(height: 12),
          child,
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final technician = widget.technician;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('تعديل بروفايل الفني', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 14, bottom: 20),
        children: [
          _section(
            'الاسم',
            Text(technician.name, style: const TextStyle(fontSize: 15)),
            hint: 'الاسم بيتغير من إعدادات الحساب، مش من هنا.',
          ),
          _section(
            'الوصف المختصر',
            TextField(
              controller: _headline,
              decoration: const InputDecoration(
                hintText: 'يساعد في السباكة',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          _section(
            'نبذة مهنية',
            TextField(
              controller: _bio,
              minLines: 3,
              maxLines: 6,
              maxLength: 400,
              decoration: const InputDecoration(
                hintText: 'اكتب خبرتك وأسلوب شغلك...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          _section(
            'الخدمات',
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final skill in _skills)
                  InputChip(
                    label: Text(skill),
                    onDeleted: () => setState(() => _skills.remove(skill)),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: const Text('خدمة'),
                  onPressed: _addSkill,
                ),
              ]),
            ]),
            hint: 'الخدمات دي اللي بتظهر للعميل في الكارت والبروفايل.',
          ),
          _section(
            'سعر الساعة (بالجنيه)',
            TextField(
              controller: _rate,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: '35',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          _section(
            'الصورة الشخصية',
            TextField(
              controller: _photo,
              decoration: const InputDecoration(
                hintText: 'رابط الصورة (https://...)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            hint: 'رفع الصور من الجهاز محتاج Firebase Storage، وده خطوة لاحقة. دلوقتي بنستخدم رابط.',
          ),
          _section(
            'مواعيد العمل',
            Column(children: [
              for (final day in _days)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(children: [
                    SizedBox(width: 62, child: Text(day, style: const TextStyle(fontSize: 13))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _hours[day],
                        decoration: const InputDecoration(
                          hintText: '8:00 ص - 6:00 م',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ]),
                ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('متاح النهارده', style: TextStyle(fontSize: 14)),
                value: _availableToday,
                activeThumbColor: kGreen,
                onChanged: (value) => setState(() => _availableToday = value),
              ),
            ]),
            hint: 'سيب اليوم فاضي لو مش متاح فيه.',
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: kGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                    )
                  : const Text('حفظ التعديلات', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }
}
