import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/delivery_request.dart';

/// عقد الوصول لبيانات قسم التوصيل.
abstract class DeliveryRepository {
  /// طلبات التوصيل بتاعة المستخدم الحالي (الأحدث الأول).
  Stream<List<DeliveryRequest>> watchMyDeliveries(String userId);

  Future<List<DeliveryRequest>> getMyDeliveries(String userId);

  Future<DeliveryRequest?> getDelivery(String deliveryId);

  /// إنشاء طلب توصيل ويرجّع الـid.
  Future<String> createDelivery(DeliveryRequest request);

  Future<void> updateStatus(String deliveryId, DeliveryStatus status);

  Future<void> cancelDelivery(String deliveryId);
}

/// تنفيذ Firestore للتوصيل. collection: deliveryRequests
class FirestoreDeliveryRepository implements DeliveryRepository {
  FirestoreDeliveryRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _deliveries =>
      _db.collection('deliveryRequests');

  /// الترتيب في Dart مش بـorderBy، عشان الطلبات القديمة اللي معندهاش
  /// createdAt تفضل ظاهرة، وكمان من غير ما نحتاج composite index
  /// (userId + createdAt). الأحدث الأول، واللي ملهاش تاريخ في الآخر.
  List<DeliveryRequest> _newestFirst(List<DeliveryRequest> deliveries) {
    deliveries.sort((first, second) {
      final firstDate = first.createdAt;
      final secondDate = second.createdAt;
      if (firstDate == null && secondDate == null) return 0;
      if (firstDate == null) return 1;
      if (secondDate == null) return -1;
      return secondDate.compareTo(firstDate);
    });
    return deliveries;
  }

  @override
  Stream<List<DeliveryRequest>> watchMyDeliveries(String userId) {
    return _deliveries
        .where('userId', isEqualTo: userId)
        .limit(50)
        .snapshots()
        .map((snapshot) => _newestFirst(
            snapshot.docs.map(DeliveryRequest.fromFirestore).toList()));
  }

  @override
  Future<List<DeliveryRequest>> getMyDeliveries(String userId) async {
    final snapshot = await _deliveries
        .where('userId', isEqualTo: userId)
        .limit(50)
        .get();
    return _newestFirst(
        snapshot.docs.map(DeliveryRequest.fromFirestore).toList());
  }

  @override
  Future<DeliveryRequest?> getDelivery(String deliveryId) async {
    final doc = await _deliveries.doc(deliveryId).get();
    return doc.exists ? DeliveryRequest.fromFirestore(doc) : null;
  }

  @override
  Future<String> createDelivery(DeliveryRequest request) async {
    final ref = await _deliveries.add(request.toFirestore());
    return ref.id;
  }

  @override
  Future<void> updateStatus(
    String deliveryId,
    DeliveryStatus status,
  ) async {
    await _deliveries.doc(deliveryId).update(<String, Object?>{
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> cancelDelivery(String deliveryId) =>
      updateStatus(deliveryId, DeliveryStatus.cancelled);
}
