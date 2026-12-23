import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/apartment_model.dart';

abstract class ApartmentRepository {
  Future<void> addApartment(ApartmentModel apartment);
  Future<ApartmentModel?> getApartmentById(String apartmentId);
  Future<List<ApartmentModel>> getAllApartments();
  Future<void> updateApartment(ApartmentModel apartment);
  Future<void> deleteApartment(String apartmentId);
}

class FirestoreApartmentRepository implements ApartmentRepository {
  CollectionReference<Map<String, dynamic>> get _apartments =>
      FirebaseFirestore.instance.collection('apartments');

  @override
  Future<void> addApartment(ApartmentModel apartment) =>
      _apartments.doc(apartment.id).set(apartment.toMap());

  @override
  Future<ApartmentModel?> getApartmentById(String apartmentId) async {
    final doc = await _apartments.doc(apartmentId).get();
    final data = doc.data();
    return data == null ? null : ApartmentModel.fromMap(data, doc.id);
  }

  @override
  Future<List<ApartmentModel>> getAllApartments() async {
    final snapshot = await _apartments.get();
    return snapshot.docs
        .map((doc) => ApartmentModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<void> updateApartment(ApartmentModel apartment) =>
      _apartments.doc(apartment.id).update(apartment.toMap());

  @override
  Future<void> deleteApartment(String apartmentId) =>
      _apartments.doc(apartmentId).delete();
}

/// بيانات محلية لحد ما تسجيل الدخول يتربط.
class MockApartmentRepository implements ApartmentRepository {
  final List<ApartmentModel> _items = [
    const ApartmentModel(
      id: 'apt_1',
      ownerId: 'owner_1',
      title: 'شقة عصرية بتصميم أنيق',
      description: 'شقة مناسبة للطلاب وقريبة من الخدمات والمواصلات.',
      address: 'وسط المدينة',
      city: 'أسوان',
      price: 5000,
      bedrooms: 3,
      bathrooms: 2,
      area: 120,
      images: [
        'assets/images/apartment1.jpg',
        'assets/images/apartment2.jpg',
      ],
      features: ['واي فاي', 'مطبخ مجهز'],
      isFurnished: true,
    ),
    const ApartmentModel(
      id: 'apt_2',
      ownerId: 'owner_2',
      title: 'استوديو بلمسات بسيطة',
      description: 'استوديو هادئ مناسب لطالب أو طالبين.',
      address: 'الحي الهادئ',
      city: 'أسوان',
      price: 3500,
      bedrooms: 2,
      bathrooms: 1,
      area: 85,
      images: ['assets/images/apartment2.jpg'],
    ),
    const ApartmentModel(
      id: 'apt_3',
      ownerId: 'owner_3',
      title: 'شقة للتمليك بإطلالة مميزة',
      description: 'شقة واسعة في منطقة سكنية.',
      address: 'منطقة سكنية',
      city: 'أسوان',
      price: 900000,
      bedrooms: 3,
      bathrooms: 2,
      area: 140,
      images: ['assets/images/apartment1.jpg'],
      type: 'sale',
    ),
  ];

  @override
  Future<void> addApartment(ApartmentModel apartment) async =>
      _items.add(apartment);

  @override
  Future<ApartmentModel?> getApartmentById(String apartmentId) async {
    for (final item in _items) {
      if (item.id == apartmentId) return item;
    }
    return null;
  }

  @override
  Future<List<ApartmentModel>> getAllApartments() async => List.of(_items);

  @override
  Future<void> updateApartment(ApartmentModel apartment) async {
    final index = _items.indexWhere((item) => item.id == apartment.id);
    if (index >= 0) _items[index] = apartment;
  }

  @override
  Future<void> deleteApartment(String apartmentId) async =>
      _items.removeWhere((item) => item.id == apartmentId);
}
