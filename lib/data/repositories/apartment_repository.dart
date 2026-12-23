import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/apartment_model.dart';

/// شقق سكني. collection: apartments
class ApartmentRepository {
  ApartmentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _apartments =>
      _firestore.collection('apartments');

  /// شقة واحدة بالـid، أو null لو مش موجودة.
  Future<ApartmentModel?> getApartmentById(String apartmentId) async {
    final doc = await _apartments.doc(apartmentId).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return ApartmentModel.fromMap(data, doc.id);
  }

  /// كل الشقق، الأحدث الأول.
  ///
  /// الترتيب في Dart مش بـorderBy، عشان الشقق القديمة اللي معندهاش
  /// createdAt تفضل ظاهرة بدل ما تستبعد من نتيجة الاستعلام.
  Future<List<ApartmentModel>> getAllApartments() async {
    final snapshot = await _apartments.get();
    final apartments = snapshot.docs
        .map((doc) => ApartmentModel.fromMap(doc.data(), doc.id))
        .toList();

    apartments.sort((first, second) {
      final firstDate = first.createdAt;
      final secondDate = second.createdAt;
      if (firstDate == null && secondDate == null) return 0;
      if (firstDate == null) return 1;
      if (secondDate == null) return -1;
      return secondDate.compareTo(firstDate);
    });

    return apartments;
  }

  /// شقق مستخدم معيّن (إعلاناتي)، الأحدث الأول.
  Stream<List<ApartmentModel>> watchApartmentsByOwner(String ownerId) {
    if (ownerId.isEmpty) return Stream.value(const <ApartmentModel>[]);
    return _apartments.where('ownerId', isEqualTo: ownerId).snapshots().map(
          (snapshot) {
        final apartments = snapshot.docs
            .map((doc) => ApartmentModel.fromMap(doc.data(), doc.id))
            .toList();
        apartments.sort((first, second) {
          final firstDate = first.createdAt;
          final secondDate = second.createdAt;
          if (firstDate == null && secondDate == null) return 0;
          if (firstDate == null) return 1;
          if (secondDate == null) return -1;
          return secondDate.compareTo(firstDate);
        });
        return apartments;
      });
  }

  /// بيضيف شقة جديدة. لو الـid فاضي، Firestore هو اللي بيختاره.
  Future<String> addApartment(ApartmentModel apartment) async {
    final data = _dataFor(apartment, isNew: true);
    if (apartment.id.isEmpty) {
      final doc = await _apartments.add(data);
      return doc.id;
    }
    await _apartments.doc(apartment.id).set(data);
    return apartment.id;
  }

  Future<void> updateApartment(ApartmentModel apartment) async {
    await _apartments
        .doc(apartment.id)
        .set(_dataFor(apartment), SetOptions(merge: true));
  }

  Future<void> deleteApartment(String apartmentId) async {
    await _apartments.doc(apartmentId).delete();
  }

  /// بيانات الشقة زي ما بتتخزن في Firestore.
  /// createdAt بيتحسب على السيرفر للشقة الجديدة، وما بيتلمسش في التعديل.
  Map<String, dynamic> _dataFor(
    ApartmentModel apartment, {
    bool isNew = false,
  }) {
    final data = apartment.toMap();

    if (apartment.createdAt != null) {
      data['createdAt'] = Timestamp.fromDate(apartment.createdAt!);
    } else if (isNew) {
      data['createdAt'] = FieldValue.serverTimestamp();
    } else {
      data.remove('createdAt');
    }

    return data;
  }
}
