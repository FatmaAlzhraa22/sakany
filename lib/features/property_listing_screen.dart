import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_top_bar.dart';

class PropertyListingScreen extends StatelessWidget {
  const PropertyListingScreen({super.key});

  static const green = Color(0xFF176047);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppTopBar(title: 'الشقق والعقارات', showBack: false),
        Expanded(
          child: SingleChildScrollView(
            // 100 تحت عشان الـ bottom nav العايم
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  ' دور على شقتكك',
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

                TextField(
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم المنطقة أو المدينة',
                    prefixIcon: const Icon(Icons.search, color: green),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    filterChip('كل الشقق', true),
                    filterChip('للإيجار', false),
                    filterChip('للتمليك', false),
                    filterChip('مفروشة', false),
                  ],
                ),

                const SizedBox(height: 25),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'العقارات المتاحة',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '3 شقق',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                propertyCard(
                  context: context,
                  image: 'assets/images/apartment1.jpg',
                  title: 'شقة عصرية بتصميم أنيق',
                  location: 'وسط المدينة',
                  price: '5,000',
                  area: '120 م²',
                  rooms: '3 غرف',
                ),

                propertyCard(
                  context: context,
                  image: 'assets/images/apartment2.jpg',
                  title: 'استوديو بلمسات بسيطة',
                  location: 'الحي الهادئ',
                  price: '3,500',
                  area: '85 م²',
                  rooms: 'غرفتين',
                ),

                propertyCard(
                  context: context,
                  image: 'assets/images/apartment1.jpg',
                  title: 'شقة بإطلالة مميزة',
                  location: 'منطقة سكنية',
                  price: '6,000',
                  area: '140 م²',
                  rooms: '3 غرف',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget filterChip(String title, bool selected) {
    return FilterChip(
      label: Text(title),
      selected: selected,
      onSelected: (_) {},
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

  static Widget propertyCard({
    required BuildContext context,
    required String image,
    required String title,
    required String location,
    required String price,
    required String area,
    required String rooms,
  }) {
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
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: Image.asset(
                  image,
                  width: double.infinity,
                  height: 190,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: double.infinity,
                    height: 190,
                    alignment: Alignment.center,
                    color: const Color(0xFFEAF1E5),
                    child: const Icon(
                      Icons.home,
                      size: 55,
                      color: green,
                    ),
                  ),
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
                    color: green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'متاحة الآن',
                    style: TextStyle(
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
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),

                Text(
                  '📍 $location',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    const Icon(
                      Icons.square_foot,
                      size: 17,
                      color: green,
                    ),
                    const SizedBox(width: 4),
                    Text(area),
                    const SizedBox(width: 15),
                    const Icon(
                      Icons.bed_outlined,
                      size: 17,
                      color: green,
                    ),
                    const SizedBox(width: 4),
                    Text(rooms),
                  ],
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$price جنيه / شهر',
                      style: const TextStyle(
                        color: green,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    ElevatedButton(
                      onPressed: () {
                        context.push('/apartment');
                      },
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
}