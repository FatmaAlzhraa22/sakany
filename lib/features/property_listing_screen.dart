import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_top_bar.dart';
import '../data/favorites.dart';
import '../data/models/apartment_model.dart';
import '../data/repositories/apartment_repository.dart';
import '../logic/cubits/apartment_cubit.dart';
import '../shared/help_common.dart';

class PropertyListingScreen extends StatelessWidget {
  const PropertyListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ApartmentCubit(context.read<ApartmentRepository>())
            ..fetchApartments(),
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
  static const _chips = [
    'كل الشقق',
    'للإيجار',
    'للتمليك',
    'مفروشة',
    'المفضلة',
  ];

  String _query = '';
  String _chip = 'كل الشقق';
  int _minRooms = 0;
  int? _maxPrice;

  // عشان البحث ما يفرقش بين أ/ا و ة/ه و ى/ي
  String _normalize(String text) => text
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');

  List<ApartmentModel> _filter(List<ApartmentModel> all, Set<String> favorites) {
    final q = _normalize(_query);
    return all.where((a) {
      final matchesChip = switch (_chip) {
        'للإيجار' => !a.isForSale,
        'للتمليك' => a.isForSale,
        'مفروشة' => a.isFurnished,
        'المفضلة' => favorites.contains(a.id),
        _ => true,
      };
      return matchesChip &&
          _normalize('${a.title} ${a.city} ${a.address}').contains(q) &&
          a.bedrooms >= _minRooms &&
          (_maxPrice == null || a.price <= _maxPrice!);
    }).toList();
  }

  String _price(double p) => p.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
      );

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheet) {
          void update(VoidCallback change) {
            setState(change);
            setSheet(() {});
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('أقل عدد غرف'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final n in [0, 1, 2, 3, 4])
                        ChoiceChip(
                          label: Text(n == 0 ? 'الكل' : '$n+'),
                          selected: _minRooms == n,
                          onSelected: (_) => update(() => _minRooms = n),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('أقصى سعر (جنيه)'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final p in [null, 3000, 4000, 5000, 7000])
                        ChoiceChip(
                          label: Text(p == null ? 'الكل' : '$p'),
                          selected: _maxPrice == p,
                          onSelected: (_) => update(() => _maxPrice = p),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppTopBar(title: 'الشقق والعقارات', showBack: false),
        Expanded(
          child: BlocBuilder<ApartmentCubit, ApartmentState>(
            builder: (context, state) => ValueListenableBuilder<Set<String>>(
              valueListenable: Favorites.ids,
              builder: (context, favorites, _) {
                final apartments = state is ApartmentsLoaded
                    ? _filter(state.apartments, favorites)
                    : <ApartmentModel>[];

                return RefreshIndicator(
                  color: green,
                  onRefresh: () =>
                      context.read<ApartmentCubit>().fetchApartments(),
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
                          suffixIcon: IconButton(
                            onPressed: _openFilters,
                            icon: Icon(
                              Icons.tune,
                              color: _minRooms > 0 || _maxPrice != null
                                  ? Colors.orange
                                  : green,
                            ),
                          ),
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
                        children: [for (final c in _chips) _filterChip(c)],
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
                              'النتائج: ${apartments.length}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      ..._content(context, state, apartments, favorites),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _content(
    BuildContext context,
    ApartmentState state,
    List<ApartmentModel> apartments,
    Set<String> favorites,
  ) {
    if (state is ApartmentError) {
      return [
        const SizedBox(height: 40),
        const Text(
          'حصل خطأ في تحميل الشقق. حاولي تاني.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Center(
          child: ElevatedButton(
            onPressed: () => context.read<ApartmentCubit>().fetchApartments(),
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
      return const [
        SizedBox(height: 40),
        Text('لا توجد شقق مطابقة', textAlign: TextAlign.center),
      ];
    }

    return [
      for (final a in apartments)
        _propertyCard(context, a, favorites.contains(a.id)),
    ];
  }

  Widget _filterChip(String title) {
    final selected = _chip == title;
    return FilterChip(
      label: Text(title),
      selected: selected,
      onSelected: (_) => setState(() => _chip = title),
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

  Widget _propertyCard(BuildContext context, ApartmentModel a, bool favorite) {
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
                child: SizedBox(
                  width: double.infinity,
                  height: 190,
                  child: AppImage(
                    src: a.images.isEmpty ? null : a.images.first,
                    placeholder: const ColoredBox(
                      color: Color(0xFFEAF1E5),
                      child: Icon(Icons.home, size: 55, color: green),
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
                    onPressed: () => Favorites.toggle(a.id),
                    icon: Icon(
                      favorite ? Icons.favorite : Icons.favorite_border,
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
                Text('الغرف: ${a.bedrooms}  •  الحمامات: ${a.bathrooms}'),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_price(a.price)} جنيه${a.isForSale ? '' : ' / شهر'}',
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
