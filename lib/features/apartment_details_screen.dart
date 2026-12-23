import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_image.dart';
import '../data/models/apartment_model.dart';
import 'property_listing_screen.dart' show money;

/// تفاصيل الشقة اللي اتختارت من القايمة (بتتبعت في الـextra من الـrouter).
class ApartmentDetailsScreen extends StatefulWidget {
  const ApartmentDetailsScreen({super.key, this.apartment});

  final ApartmentModel? apartment;

  @override
  State<ApartmentDetailsScreen> createState() => _ApartmentDetailsScreenState();
}

class _ApartmentDetailsScreenState extends State<ApartmentDetailsScreen> {
  static const green = Color(0xFF176047);
  static const background = Color(0xFFF7F9F6);

  int _selected = 0;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/apartments');
    }
  }

  @override
  Widget build(BuildContext context) {
    final apartment = widget.apartment;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: apartment == null
              ? _missing(context)
              : _details(context, apartment),
        ),
      ),
    );
  }

  Widget _missing(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.home_work_outlined, size: 64, color: green),
            const SizedBox(height: 16),
            const Text(
              'مفيش شقة مختارة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'اختاري شقة من قايمة الشقق عشان تشوفي تفاصيلها.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, height: 1.6),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go('/apartments'),
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
              child: const Text('رجوع للشقق'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _details(BuildContext context, ApartmentModel apartment) {
    final images = apartment.images;
    final current = images.isEmpty
        ? null
        : images[_selected.clamp(0, images.length - 1)];
    final location = [apartment.city, apartment.address]
        .where((part) => part.trim().isNotEmpty)
        .join(' - ');

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    AppImage(path: current, height: 270),
                    Positioned(
                      top: 15,
                      right: 15,
                      child: circleButton(Icons.arrow_forward, _back),
                    ),
                    Positioned(
                      top: 15,
                      left: 15,
                      child: circleButton(Icons.favorite_border, () {}),
                    ),
                    if (images.length > 1)
                      Positioned(
                        bottom: 15,
                        left: 15,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_selected + 1} / ${images.length}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),

                if (images.length > 1)
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length,
                      itemBuilder: (context, index) {
                        final selected = index == _selected;

                        return GestureDetector(
                          onTap: () => setState(() => _selected = index),
                          child: Container(
                            width: 85,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected ? green : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: AppImage(
                              path: images[index],
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              apartment.title.isEmpty
                                  ? 'شقة للايجار'
                                  : apartment.title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${money(apartment.price)} جنيه',
                            style: const TextStyle(
                              color: green,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: green,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              location.isEmpty ? 'أسوان' : location,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      Row(
                        children: [
                          Expanded(
                            child: detailItem(
                              Icons.bed_outlined,
                              '${apartment.bedrooms}',
                              'عدد الغرف',
                            ),
                          ),
                          Expanded(
                            child: detailItem(
                              Icons.bathtub_outlined,
                              '${apartment.bathrooms}',
                              'عدد الحمامات',
                            ),
                          ),
                          Expanded(
                            child: detailItem(
                              apartment.isAvailable
                                  ? Icons.check_circle_outline
                                  : Icons.block_outlined,
                              apartment.isAvailable ? 'متاحة' : 'مش متاحة',
                              'حالة الشقة',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      sectionTitle('عن العقار'),
                      const SizedBox(height: 12),
                      Text(
                        apartment.description.isEmpty
                            ? 'مفيش وصف مكتوب للشقة دي.'
                            : apartment.description,
                        style: const TextStyle(
                          color: Colors.black54,
                          height: 1.8,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 30),

                      sectionTitle('العنوان'),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              color: green,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                location.isEmpty ? 'أسوان' : location,
                                style: const TextStyle(height: 1.6),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      sectionTitle('صاحب العقار'),
                      const SizedBox(height: 15),

                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Color(0xFFEAF1E5),
                              child: Icon(Icons.person, color: green),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'معلن العقار',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'تقدر تتواصل معاه من الشات',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.verified, color: green),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(14),
          color: Colors.white,
          child: SizedBox(
            width: double.infinity,
            height: 53,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/chat'),
              icon: const Icon(Icons.chat_outlined),
              label: const Text('تواصل مع المعلن'),
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget circleButton(
    IconData icon,
    VoidCallback onPressed,
  ) {
    return CircleAvatar(
      backgroundColor: Colors.white,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: green),
      ),
    );
  }

  static Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  static Widget detailItem(
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(icon, color: green, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
