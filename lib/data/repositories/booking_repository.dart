import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/booking.dart';

/// عقد الوصول لبيانات الحجوزات.
abstract class BookingRepository {
  /// حجوزات المستخدم الحالي (الأحدث الأول).
  Stream<List<Booking>> watchMyBookings(String userId);

  Future<List<Booking>> getMyBookings(String userId);

  /// طلبات فني معيّن (شاشة الفني).
  Stream<List<Booking>> watchTechnicianBookings(String technicianId);

  Future<Booking?> getBooking(String bookingId);

  /// إنشاء حجز جديد ويرجّع الـid.
  Future<String> createBooking(Booking booking);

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

  @override
  Stream<List<Booking>> watchMyBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Booking.fromFirestore).toList());
  }

  @override
  Future<List<Booking>> getMyBookings(String userId) async {
    final snapshot = await _bookings
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();
    return snapshot.docs.map(Booking.fromFirestore).toList();
  }

  @override
  Stream<List<Booking>> watchTechnicianBookings(String technicianId) {
    return _bookings
        .where('technicianId', isEqualTo: technicianId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Booking.fromFirestore).toList());
  }

  @override
  Future<Booking?> getBooking(String bookingId) async {
    final doc = await _bookings.doc(bookingId).get();
    return doc.exists ? Booking.fromFirestore(doc) : null;
  }

  @override
  Future<String> createBooking(Booking booking) async {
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
