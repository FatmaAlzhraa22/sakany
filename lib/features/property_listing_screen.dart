import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_image.dart';
import '../core/widgets/app_top_bar.dart';
import '../core/widgets/search_field.dart';
import '../data/models/apartment_model.dart';
import '../logic/cubits/apartment_cubit.dart';

/// قايمة الشقق: البيانات من Firestore عن طريق ApartmentCubit.
class PropertyListingScreen extends StatefulWidget {
  const PropertyListingScreen({super.key});

  @override
  State<PropertyListingScreen> createState() => _PropertyListingScreenState();
}

class _PropertyListingScreenState extends State<PropertyListingScreen> {
  static const green = Color(0xFF176047);

  String _query = '';
  bool _availableOnly = false;

  @override
  void initState() {
    super.initState();
    // أول مرة الشاشة تفتح، بنجيب الشقق من Firestore.
    final cubit = context.read<ApartmentCubit>();
    if (cubit.state is ApartmentInitial) {
      cubit.fetchApartments();
    }
  }

  /// فلترة البحث (الاسم / المدينة / العنوان) والفلتر المختار.
  List<ApartmentModel> _visible(List<ApartmentModel> apartments) {
    final query = _query.trim().toLowerCase();

    return apartments.where((apartment) {
      if (_availableOnly && !apartment.isAvailable) return false;
      if (query.isEmpty) return true;

      return apartment.title.toLowerCase().contains(query) ||
          apartment.city.toLowerCase().contains(query) ||
          apartment.address.toLowerCase().contains(query);
    }).toList();
  }

  void _openDetails(ApartmentModel apartment) {
    context.push('/apartment', extra: apartment);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppTopBar(title: 'الشقق والعقارات', showBack: false),
        Expanded(
          child: RefreshIndicator(
            color: green,
            onRefresh: () => context.read<ApartmentCubit>().fetchApartments(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              // 100 تحت عشان الـ bottom nav العايم
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                const Text(
                  'ابحث عن شقتك',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'اكتشف أفضل الشقق المناسبة لك',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),

                SearchField(
                  hint: 'ابحث باسم المنطقة أو المدينة',
                  onChanged: (value) => setState(() => _query = value),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    _filterChip(
                      'كل الشقق',
                      selected: !_availableOnly,
                      onTap: () => setState(() => _availableOnly = false),
                    ),
                    const SizedBox(width: 8),
                    _filterChip(
                      'متاحة الآن',
                      selected: _availableOnly,
                      onTap: () => setState(() => _availableOnly = true),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                BlocBuilder<ApartmentCubit, ApartmentState>(
                  builder: (context, state) {
                    if (state is ApartmentLoading || state is ApartmentInitial) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 70),
                        child: Center(
                          child: CircularProgressIndicator(color: green),
                        ),
                      );
                    }

                    if (state is ApartmentError) {
                      return _message(
                        icon: Icons.cloud_off_rounded,
                        title: 'مقدرناش نجيب الشقق',
                        body: state.message,
                        onRetry: () =>
                            context.read<ApartmentCubit>().fetchApartments(),
                      );
                    }

                    final all = state is ApartmentsLoaded
                        ? state.apartments
                        : const <ApartmentModel>[];

                    if (all.isEmpty) {
                      return _message(
                        icon: Icons.home_work_outlined,
                        title: 'مفيش شقق معروضة دلوقتي',
                        body: 'أول ما حد يضيف شقة هتظهر هنا.',
                      );
                    }

                    final apartments = _visible(all);
                    if (apartments.isEmpty) {
                      return _message(
                        icon: Icons.search_off_rounded,
                        title: 'مفيش نتيجة للبحث',
                        body: 'جرّبي اسم منطقة تاني، أو اختاري «كل الشقق».',
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'العقارات المتاحة',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${apartments.length} شقق',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        for (final apartment in apartments)
                          _propertyCard(context, apartment),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterChip(
    String title, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(title),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFFDCECE2),
      checkmarkColor: green,
      labelStyle: TextStyle(
        color: selected ? green : Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: Colors.white,
      side: BorderSide.none,
    );
  }

  Widget _propertyCard(BuildContext context, ApartmentModel apartment) {
    final location = [apartment.city, apartment.address]
        .where((part) => part.trim().isNotEmpty)
        .join(' - ');

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AppImage(
                path: apartment.images.isEmpty ? null : apartment.images.first,
                height: 190,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
              ),

              Positioned(
                top: 12,
                right: 12,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.favorite_border,
                      color: green,
                      size: 20,
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: apartment.isAvailable
                        ? green
                        : const Color(0xFF8A8A8A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    apartment.isAvailable ? 'متاحة الآن' : 'مش متاحة',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  apartment.title.isEmpty ? 'شقة للايجار' : apartment.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),

                Text(
                  location.isEmpty ? '📍 أسوان' : '📍 $location',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    if (apartment.bedrooms > 0) ...[
                      const Icon(
                        Icons.bed_outlined,
                        size: 17,
                        color: green,
                      ),
                      const SizedBox(width: 4),
                      Text('${apartment.bedrooms} غرف'),
                    ],
                    if (apartment.bedrooms > 0 && apartment.bathrooms > 0)
                      const SizedBox(width: 15),
                    if (apartment.bathrooms > 0) ...[
                      const Icon(
                        Icons.bathtub_outlined,
                        size: 17,
                        color: green,
                      ),
                      const SizedBox(width: 4),
                      Text('${apartment.bathrooms} حمام'),
                    ],
                  ],
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${money(apartment.price)} جنيه / شهر',
                      style: const TextStyle(
                        color: green,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    ElevatedButton(
                      onPressed: () => _openDetails(apartment),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('عرض التفاصيل'),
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

  Widget _message({
    required IconData icon,
    required String title,
    required String body,
    VoidCallback? onRetry,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      child: Column(
        children: [
          Icon(icon, size: 54, color: green),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, height: 1.6),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, color: green),
              label: const Text(
                'جرّبي تاني',
                style: TextStyle(color: green, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 5000 -> 5,000 (من غير أي package زيادة).
String money(num value) {
  final digits = value.round().abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }

  return value < 0 ? '-$buffer' : buffer.toString();
}
