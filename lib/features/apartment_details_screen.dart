import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/favorites.dart';
import '../data/models/apartment_model.dart';
import '../shared/help_common.dart';

class ApartmentDetailsScreen extends StatefulWidget {
  const ApartmentDetailsScreen({super.key, required this.apartment});

  final ApartmentModel apartment;

  @override
  State<ApartmentDetailsScreen> createState() => _ApartmentDetailsScreenState();
}

class _ApartmentDetailsScreenState extends State<ApartmentDetailsScreen> {
  static const green = Color(0xFF176047);
  int _selected = 0;

  Widget _image(String? src) => AppImage(
        src: src,
        placeholder: const ColoredBox(
          color: Color(0xFFEAF1E5),
          child: Icon(Icons.home, color: green),
        ),
      );

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      );

  Widget _item(IconData icon, String value, String label) => Expanded(
        child: Column(
          children: [
            Icon(icon, color: green),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final a = widget.apartment;
    final images = a.images;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F6),
      appBar: AppBar(
        title: const Text('تفاصيل الشقة'),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: Favorites.ids,
            builder: (_, favorites, __) => IconButton(
              onPressed: () => Favorites.toggle(a.id),
              icon: Icon(
                favorites.contains(a.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: green,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: SizedBox(
              height: 250,
              child: _image(images.isEmpty ? null : images[_selected]),
            ),
          ),
          if (images.length > 1)
            SizedBox(
              height: 75,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => setState(() => _selected = i),
                  child: Container(
                    width: 80,
                    margin: const EdgeInsetsDirectional.only(top: 8, end: 8),
                    child: _image(images[i]),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          Text(a.title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            '${a.price.toStringAsFixed(0)} جنيه${a.isForSale ? '' : ' / شهر'}',
            style: const TextStyle(
                color: green, fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('📍 ${a.city}، ${a.address}'),
          const SizedBox(height: 20),
          Row(
            children: [
              if (a.area > 0)
                _item(Icons.square_foot, '${a.area} م²', 'المساحة'),
              _item(Icons.bed_outlined, '${a.bedrooms}', 'الغرف'),
              _item(Icons.bathtub_outlined, '${a.bathrooms}', 'الحمامات'),
            ],
          ),
          _title('عن العقار'),
          Text(a.description,
              style: const TextStyle(color: Colors.black54, height: 1.8)),
          if (a.features.isNotEmpty) ...[
            _title('المميزات والخدمات'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final f in a.features) Chip(label: Text(f))],
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: ElevatedButton.icon(
            onPressed: () => context.push('/chat'),
            icon: const Icon(Icons.chat_outlined),
            label: const Text('تواصل مع المعلن'),
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ),
      ),
    );
  }
}
