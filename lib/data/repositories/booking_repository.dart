import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/request_model.dart';

/// عقد الوصول لبيانات الحجوزات.
abstract class BookingRepository {
  /// حجوزات المستخدم الحالي (الأحدث الأول).
  Stream<List<RequestModel>> watchMyBookings(String userId);

  Future<List<RequestModel>> getMyBookings(String userId);

  /// طلبات فني معيّن (شاشة الفني).
  Stream<List<RequestModel>> watchTechnicianBookings(String technicianId);

  Future<RequestModel?> getBooking(String bookingId);

  /// إنشاء حجز جديد ويرجّع الـid.
  Future<String> createBooking(RequestModel booking);

  Future<void> updateStatus(String bookingId, BookingStatus status);

  Future<void> cancelBooking(String bookingId);
}

/// تنفيذ Firestore للحجوزات. collection: bookings
class FirestoreBookingRepository implements BookingRepository {
  FirestoreBookingRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('bookings');

  /// الترتيب في Dart مش بـorderBy، عشان الحجوزات القديمة اللي معندهاش
  /// createdAt تفضل ظاهرة، وكمان من غير ما نحتاج composite index
  /// (userId/technicianId + createdAt). الأحدث الأول، واللي ملهاش تاريخ في الآخر.
  List<RequestModel> _newestFirst(List<RequestModel> bookings) {
    bookings.sort((first, second) {
      final firstDate = first.createdAt;
      final secondDate = second.createdAt;
      if (firstDate == null && secondDate == null) return 0;
      if (firstDate == null) return 1;
      if (secondDate == null) return -1;
      return secondDate.compareTo(firstDate);
    });
    return bookings;
  }

  @override
  Stream<List<RequestModel>> watchMyBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .limit(50)
        .snapshots()
        .map((snapshot) => _newestFirst(
            snapshot.docs.map(RequestModel.fromFirestore).toList()));
  }

  @override
  Future<List<RequestModel>> getMyBookings(String userId) async {
    final snapshot = await _bookings
        .where('userId', isEqualTo: userId)
        .limit(50)
        .get();
    return _newestFirst(snapshot.docs.map(RequestModel.fromFirestore).toList());
  }

  @override
  Stream<List<RequestModel>> watchTechnicianBookings(String technicianId) {
    return _bookings
        .where('technicianId', isEqualTo: technicianId)
        .limit(50)
        .snapshots()
        .map((snapshot) => _newestFirst(
            snapshot.docs.map(RequestModel.fromFirestore).toList()));
  }

  @override
  Future<RequestModel?> getBooking(String bookingId) async {
    final doc = await _bookings.doc(bookingId).get();
    return doc.exists ? RequestModel.fromFirestore(doc) : null;
  }

  @override
  Future<String> createBooking(RequestModel booking) async {
    final ref = await _bookings.add(booking.toFirestore());
    return ref.id;
  }

  @override
  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    await _bookings.doc(bookingId).update(<String, Object?>{
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> cancelBooking(String bookingId) =>
      updateStatus(bookingId, BookingStatus.cancelled);
}
