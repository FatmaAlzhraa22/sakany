import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_top_bar.dart';
import '../data/models/apartment_model.dart';
import '../data/repositories/apartment_repository.dart';
import '../logic/cubits/apartment_cubit.dart';

class PropertyListingScreen extends StatelessWidget {
  const PropertyListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApartmentCubit(ApartmentRepository())..fetchApartments(),
      child: const _PropertyListingView(),
    );
  }
}

class _PropertyListingView extends StatefulWidget {
  const _PropertyListingView();

  @override
  State<_PropertyListingView> createState() => _PropertyListingViewState();
}

class _PropertyListingViewState extends State<_PropertyListingView> {
  static const green = Color(0xFF176047);

  String _query = '';

  List<ApartmentModel> _filter(List<ApartmentModel> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((a) {
      return a.title.toLowerCase().contains(q) ||
          a.city.toLowerCase().contains(q) ||
          a.address.toLowerCase().contains(q);
    }).toList();
  }

  String _price(double p) => p.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppTopBar(title: 'الشقق والعقارات', showBack: false),
        Expanded(
          child: BlocBuilder<ApartmentCubit, ApartmentState>(
            builder: (context, state) {
              final apartments = state is ApartmentsLoaded
                  ? _filter(state.apartments)
                  : <ApartmentModel>[];

              return RefreshIndicator(
                color: green,
                onRefresh: () => context.read<ApartmentCubit>().fetchApartments(),
                child: ListView(
                  // 100 تحت عشان الـ bottom nav العايم
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  children: [
                    const Text(
                      'دور على شقتك',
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
                      onChanged: (v) => setState(() => _query = v),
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
                        _filterChip('كل الشقق', true),
                        _filterChip('للإيجار', false),
                        _filterChip('للتمليك', false),
                        _filterChip('مفروشة', false),
                      ],
                    ),
                    const SizedBox(height: 25),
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
                        if (state is ApartmentsLoaded)
                          Text(
                            '${apartments.length} شقق',
                            style: const TextStyle(color: Colors.grey),
                          ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    ..._content(context, state, apartments),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _content(
    BuildContext context,
    ApartmentState state,
    List<ApartmentModel> apartments,
  ) {
    if (state is ApartmentError) {
      return [
        const SizedBox(height: 40),
        const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey),
        const SizedBox(height: 12),
        Text(
  state.message,
  textAlign: TextAlign.center,
),
        const SizedBox(height: 12),
        Center(
          child: ElevatedButton(
            onPressed: () => context.read<ApartmentCubit>().fetchApartments(),
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
            ),
            child: const Text('إعادة المحاولة'),
          ),
        ),
      ];
    }

    if (state is! ApartmentsLoaded) {
      return const [
        SizedBox(height: 40),
        Center(child: CircularProgressIndicator(color: green)),
      ];
    }

    if (apartments.isEmpty) {
      return [
        const SizedBox(height: 40),
        const Icon(Icons.home_outlined, size: 48, color: Colors.grey),
        const SizedBox(height: 12),
        Text(
          _query.trim().isEmpty
              ? 'لا توجد شقق حالياً'
              : 'لا توجد شقق مطابقة للبحث',
          textAlign: TextAlign.center,
        ),
      ];
    }

    return [for (final a in apartments) _propertyCard(context, a)];
  }

  Widget _filterChip(String title, bool selected) {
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

  Widget _placeholder() {
    return Container(
      width: double.infinity,
      height: 190,
      alignment: Alignment.center,
      color: const Color(0xFFEAF1E5),
      child: const Icon(Icons.home, size: 55, color: green),
    );
  }

  Widget _image(ApartmentModel a) {
    if (a.images.isEmpty) return _placeholder();
    return Image.network(
      a.images.first,
      width: double.infinity,
      height: 190,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _propertyCard(BuildContext context, ApartmentModel a) {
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
                child: _image(a),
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
                    color: a.isAvailable ? green : Colors.grey,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    a.isAvailable ? 'متاحة الآن' : 'غير متاحة',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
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
                  a.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '📍 ${a.city}${a.address.isEmpty ? '' : '، ${a.address}'}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Icon(Icons.bed_outlined, size: 17, color: green),
                    const SizedBox(width: 4),
                    Text('${a.bedrooms} غرف'),
                    const SizedBox(width: 15),
                    const Icon(Icons.bathtub_outlined, size: 17, color: green),
                    const SizedBox(width: 4),
                    Text('${a.bathrooms} حمام'),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_price(a.price)} جنيه / شهر',
                      style: const TextStyle(
                        color: green,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => context.push('/apartment', extra: a),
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