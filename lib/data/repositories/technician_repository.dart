import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/review_model.dart';
import '../models/service_category.dart';
import '../models/technician.dart';

/// عقد الوصول لبيانات الفنيين والتصنيفات والتقييمات.
/// الشاشات بتتعامل مع الـinterface ده بس، فالتبديل بين Firestore
/// والبيانات المحلية بيحصل في مكان واحد (AppRepositories).
abstract class TechnicianRepository {
  /// كل الفنيين، أو فنيين تصنيف معين. [onlyAvailable] بتفلتر المتاحين النهارده.
  Stream<List<Technician>> watchTechnicians({
    String? categoryId,
    bool onlyAvailable = false,
  });

  Future<List<Technician>> getTechnicians({String? categoryId});

  Stream<Technician?> watchTechnician(String technicianId);

  Future<Technician?> getTechnician(String technicianId);

  /// بروفايل الفني بتاع المستخدم المسجّل (ownerId == uid)، لو عنده بروفايل.
  Future<Technician?> getTechnicianByOwner(String ownerId);

  /// إنشاء بروفايل فني جديد لصاحب الحساب (ownerId = uid)، ويرجّع الـid.
  Future<String> createProfile(Technician technician);

  /// الفني بيعدّل بروفايله (نبذة، خدمات، سعر، صورة، مواعيد).
  Future<void> updateProfile(Technician technician);

  Stream<List<ReviewModel>> watchReviews(String technicianId);

  Future<void> addReview(ReviewModel review);

  Stream<List<ServiceCategory>> watchCategories();
}

/// تنفيذ Firestore للفنيين.
///
/// collections: technicians, serviceCategories, reviews
class FirestoreTechnicianRepository implements TechnicianRepository {
  FirestoreTechnicianRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _technicians =>
      _db.collection('technicians');
  CollectionReference<Map<String, dynamic>> get _reviews =>
      _db.collection('reviews');
  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection('serviceCategories');

  Query<Map<String, dynamic>> _query({String? categoryId}) {
    if (categoryId == null || categoryId.isEmpty) {
      return _technicians.orderBy('rating', descending: true);
    }
    // من غير orderBy، عشان (categoryIds + rating) كانت محتاجة composite
    // index والترتيب بقى في Dart جوه _map.
    return _technicians.where('categoryIds', arrayContains: categoryId);
  }

  List<Technician> _map(
    QuerySnapshot<Map<String, dynamic>> snapshot, {
    required bool onlyAvailable,
  }) {
    final result = snapshot.docs.map(Technician.fromFirestore).toList();

    // الترتيب في Dart مش بـorderBy: الأعلى تقييماً الأول.
    // (rating نوعه double مش nullable، والقيمة الناقصة بتتقرأ صفر.)
    result.sort((first, second) => second.rating.compareTo(first.rating));

    if (!onlyAvailable) return result;
    return result.where((technician) => technician.isAvailableToday).toList();
  }

  @override
  Stream<List<Technician>> watchTechnicians({
    String? categoryId,
    bool onlyAvailable = false,
  }) {
    return _query(categoryId: categoryId)
        .snapshots()
        .map((snapshot) => _map(snapshot, onlyAvailable: onlyAvailable));
  }

  @override
  Future<List<Technician>> getTechnicians({String? categoryId}) async {
    final snapshot = await _query(categoryId: categoryId).get();
    return _map(snapshot, onlyAvailable: false);
  }

  @override
  Stream<Technician?> watchTechnician(String technicianId) {
    return _technicians
        .doc(technicianId)
        .snapshots()
        .map((doc) => doc.exists ? Technician.fromFirestore(doc) : null);
  }

  @override
  Future<Technician?> getTechnician(String technicianId) async {
    final doc = await _technicians.doc(technicianId).get();
    return doc.exists ? Technician.fromFirestore(doc) : null;
  }

  @override
  Future<Technician?> getTechnicianByOwner(String ownerId) async {
    if (ownerId.isEmpty) return null;
    final snapshot = await _technicians
        .where('ownerId', isEqualTo: ownerId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return Technician.fromFirestore(snapshot.docs.first);
  }

  @override
  Future<String> createProfile(Technician technician) async {
    final data = technician.toFirestore();
    // تاريخ الإنشاء بيتحسب على السيرفر، والتعديل بياخد updatedAt لوحده.
    data['createdAt'] = FieldValue.serverTimestamp();
    final ref = await _technicians.add(data);
    return ref.id;
  }

  @override
  Future<void> updateProfile(Technician technician) async {
    final data = technician.toFirestore();
    // مبنكتبش createdAt وقت التعديل، عشان تاريخ الإنشاء ما يتغيرش.
    if (technician.createdAt == null) data.remove('createdAt');
    await _technicians
        .doc(technician.id)
        .set(data, SetOptions(merge: true));
  }

  @override
  Stream<List<ReviewModel>> watchReviews(String technicianId) {
    return _reviews
        .where('technicianId', isEqualTo: technicianId)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      // الترتيب في Dart مش بـorderBy (كان محتاج composite index على
      // technicianId + createdAt). الأحدث الأول، واللي ملهاش تاريخ في الآخر.
      final reviews = snapshot.docs.map(ReviewModel.fromFirestore).toList();
      reviews.sort((first, second) {
        final firstDate = first.createdAt;
        final secondDate = second.createdAt;
        if (firstDate == null && secondDate == null) return 0;
        if (firstDate == null) return 1;
        if (secondDate == null) return -1;
        return secondDate.compareTo(firstDate);
      });
      return reviews;
    });
  }

  @override
  Future<void> addReview(ReviewModel review) async {
    await _reviews.add(review.toFirestore());
  }

  @override
  Stream<List<ServiceCategory>> watchCategories() {
    // من غير orderBy (كان محتاج composite index على isActive + sortOrder)،
    // والترتيب بقى في Dart حسب sortOrder.
    return _categories.where('isActive', isEqualTo: true).snapshots().map(
      (snapshot) {
        final categories =
            snapshot.docs.map(ServiceCategory.fromFirestore).toList();
        categories.sort(
            (first, second) => first.sortOrder.compareTo(second.sortOrder));
        return categories;
      },
    );
  }
}
