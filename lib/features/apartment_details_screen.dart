import 'package:flutter/material.dart';

class ApartmentDetailsScreen extends StatelessWidget {
  const ApartmentDetailsScreen({super.key});

  static const green = Color(0xFF176047);
  static const background = Color(0xFFF7F9F6);

  @override
  Widget build(BuildContext context) {
    final images = [
      'assets/images/apartment1.jpg',
      'assets/images/apartment2.jpg',
      'assets/images/apartment1.jpg',
      'assets/images/apartment2.jpg',
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Image.asset(
                            images[0],
                            width: double.infinity,
                            height: 270,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 15,
                            right: 15,
                            child: circleButton(
                              Icons.arrow_forward,
                              () => Navigator.pop(context),
                            ),
                          ),
                          Positioned(
                            top: 15,
                            left: 15,
                            child: circleButton(
                              Icons.favorite_border,
                              () {},
                            ),
                          ),
                          Positioned(
                            bottom: 15,
                            left: 15,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '1 / 4',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(
                        height: 80,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(8),
                          scrollDirection: Axis.horizontal,
                          itemCount: images.length,
                          itemBuilder: (context, index) {
                            return Container(
                              width: 85,
                              margin: const EdgeInsets.only(left: 8),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  images[index],
                                  fit: BoxFit.cover,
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
                                const Expanded(
                                  child: Text(
                                    'شقة عصرية بتصميم أنيق',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Text(
                                  '\$1,450',
                                  style: TextStyle(
                                    color: green,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            const Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  color: green,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'وسط مدينة أسوان',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 25),

                            Row(
                              children: [
                                Expanded(
                                  child: detailItem(
                                    Icons.square_foot,
                                    '110 م²',
                                    'مساحة الشقة',
                                  ),
                                ),
                                Expanded(
                                  child: detailItem(
                                    Icons.bathtub_outlined,
                                    '2 حمام',
                                    'عدد الحمامات',
                                  ),
                                ),
                                Expanded(
                                  child: detailItem(
                                    Icons.bed_outlined,
                                    'غرفتين نوم',
                                    'عدد الغرف',
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 30),

                            sectionTitle('عن العقار'),
                            const SizedBox(height: 12),
                            const Text(
                              'شقة عصرية تتميز بتصميم أنيق ومساحات مريحة، '
                              'وتضم غرفة معيشة واسعة ومطبخ مجهز وغرف نوم مريحة. '
                              'تقع في موقع مميز بالقرب من الخدمات الأساسية '
                              'والمراكز التجارية ووسائل المواصلات.',
                              style: TextStyle(
                                color: Colors.black54,
                                height: 1.8,
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 30),

                            sectionTitle('المميزات والخدمات'),
                            const SizedBox(height: 18),

                            Wrap(
                              spacing: 20,
                              runSpacing: 20,
                              children: [
                                featureItem(Icons.wifi, 'واي فاي'),
                                featureItem(Icons.ac_unit, 'تكييف مركزي'),
                                featureItem(
                                  Icons.local_parking,
                                  'موقف سيارات',
                                ),
                                featureItem(Icons.kitchen, 'مطبخ مجهز'),
                                featureItem(Icons.security, 'حراسة وأمان'),
                                featureItem(Icons.elevator, 'مصعد'),
                              ],
                            ),

                            const SizedBox(height: 30),

                            sectionTitle('الموقع على الخريطة'),
                            const SizedBox(height: 15),

                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.asset(
                                'assets/images/aswan_map.jpg',
                                height: 160,
                                width: double.infinity,
                                fit: BoxFit.cover,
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
                                    child: Icon(
                                      Icons.person,
                                      color: green,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'أحمد محمد',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'معلن العقار',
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
                    onPressed: () {},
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
          ),
        ),
      ),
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

  static Widget featureItem(IconData icon, String title) {
    return SizedBox(
      width: 125,
      child: Row(
        children: [
          Icon(icon, color: green, size: 19),
          const SizedBox(width: 7),
          Flexible(child: Text(title)),
        ],
      ),
    );
  }
}