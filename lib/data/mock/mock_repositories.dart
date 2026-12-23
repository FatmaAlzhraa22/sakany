import 'dart:async';

import '../models/user_model.dart';
import '../models/request_model.dart';
import '../models/delivery_request.dart';
import '../models/review_model.dart';
import '../models/service_category.dart';
import '../models/technician.dart';
import '../repositories/booking_repository.dart';
import '../repositories/delivery_repository.dart';
import '../repositories/technician_repository.dart';
import '../repositories/user_repository.dart';
import 'mock_data.dart';

/// تنفيذات محلية للـrepositories: بتشتغل على قوائم في الذاكرة
/// وبتعمل streams بتتحدث مع أي تعديل، بنفس شكل Firestore.
/// الهدف إن الشاشات ما تعرفش الفرق، والتبديل يحصل من AppRepositories.

class MockUserRepository implements UserRepository {
  MockUserRepository({UserModel? user}) : _user = user ?? MockData.currentUser;

  UserModel _user;

  @override
  Future<UserModel?> getUser(String userId) async =>
      _user.id == userId ? _user : null;

  @override
  Stream<UserModel?> watchUser(String userId) async* {
    yield _user.id == userId ? _user : null;
  }

  @override
  Future<void> saveUser(UserModel user) async => _user = user;
}

class MockTechnicianRepository implements TechnicianRepository {
  MockTechnicianRepository({
    List<Technician>? technicians,
    List<ReviewModel>? reviews,
    List<ServiceCategory>? categories,
  })  : _technicians = List<Technician>.of(technicians ?? MockData.technicians),
        _reviews = List<ReviewModel>.of(reviews ?? MockData.reviews),
        _categories =
            List<ServiceCategory>.of(categories ?? MockData.categories);

  final List<Technician> _technicians;
  final List<ReviewModel> _reviews;
  final List<ServiceCategory> _categories;
  final StreamController<void> _technicianChanges =
      StreamController<void>.broadcast();
  final StreamController<void> _reviewChanges =
      StreamController<void>.broadcast();

  List<Technician> _filter(String? categoryId, bool onlyAvailable) {
    final list = _technicians.where((technician) {
      if (categoryId != null &&
          categoryId.isNotEmpty &&
          !technician.servesCategory(categoryId)) {
        return false;
      }
      if (onlyAvailable && !technician.isAvailableToday) return false;
      return true;
    }).toList();
    list.sort((a, b) => b.rating.compareTo(a.rating));
    return List<Technician>.unmodifiable(list);
  }

  @override
  Stream<List<Technician>> watchTechnicians({
    String? categoryId,
    bool onlyAvailable = false,
  }) async* {
    yield _filter(categoryId, onlyAvailable);
    await for (final _ in _technicianChanges.stream) {
      yield _filter(categoryId, onlyAvailable);
    }
  }

  @override
  Future<List<Technician>> getTechnicians({String? categoryId}) async =>
      _filter(categoryId, false);

  @override
  Stream<Technician?> watchTechnician(String technicianId) async* {
    yield _find(technicianId);
    await for (final _ in _technicianChanges.stream) {
      yield _find(technicianId);
    }
  }

  @override
  Future<Technician?> getTechnicianByOwner(String ownerId) async {
    for (final technician in _technicians) {
      if (technician.ownerId == ownerId) return technician;
    }
    return null;
  }

  @override
  Future<Technician?> getTechnician(String technicianId) async =>
      _find(technicianId);

  Technician? _find(String technicianId) {
    for (final technician in _technicians) {
      if (technician.id == technicianId) return technician;
    }
    return null;
  }

  @override
  Future<String> createProfile(Technician technician) async {
    final id = technician.id.isEmpty
        ? 'tech_${_technicians.length + 1}'
        : technician.id;
    _technicians.add(technician);
    _technicianChanges.add(null);
    return id;
  }

  @override
  Future<void> updateProfile(Technician technician) async {
    final index = _technicians.indexWhere((item) => item.id == technician.id);
    if (index < 0) {
      _technicians.add(technician);
    } else {
      _technicians[index] = technician;
    }
    _technicianChanges.add(null);
  }

  @override
  Stream<List<ReviewModel>> watchReviews(String technicianId) async* {
    List<ReviewModel> current() {
      final list =
          _reviews.where((review) => review.technicianId == technicianId).toList();
      list.sort((a, b) {
        final aDate = a.createdAt ?? DateTime(2000);
        final bDate = b.createdAt ?? DateTime(2000);
        return bDate.compareTo(aDate);
      });
      return List<ReviewModel>.unmodifiable(list);
    }

    yield current();
    await for (final _ in _reviewChanges.stream) {
      yield current();
    }
  }

  @override
  Future<void> addReview(ReviewModel review) async {
    _reviews.insert(0, review);
    _reviewChanges.add(null);
  }

  @override
  Stream<List<ServiceCategory>> watchCategories() async* {
    yield _categories;
  }
}

class MockBookingRepository implements BookingRepository {
  MockBookingRepository({List<RequestModel>? bookings})
      : _bookings = List<RequestModel>.of(bookings ?? MockData.bookings);

  final List<RequestModel> _bookings;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 1000;

  List<RequestModel> _forUser(String userId) {
    final list = _bookings.where((booking) => booking.userId == userId).toList();
    list.sort((a, b) {
      final aDate = a.createdAt ?? DateTime(2000);
      final bDate = b.createdAt ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });
    return List<RequestModel>.unmodifiable(list);
  }

  @override
  Stream<List<RequestModel>> watchMyBookings(String userId) async* {
    yield _forUser(userId);
    await for (final _ in _changes.stream) {
      yield _forUser(userId);
    }
  }

  @override
  Future<List<RequestModel>> getMyBookings(String userId) async => _forUser(userId);

  @override
  Stream<List<RequestModel>> watchTechnicianBookings(String technicianId) async* {
    List<RequestModel> current() => List<RequestModel>.unmodifiable(
          _bookings.where((booking) => booking.technicianId == technicianId),
        );

    yield current();
    await for (final _ in _changes.stream) {
      yield current();
    }
  }

  @override
  Future<RequestModel?> getBooking(String bookingId) async {
    for (final booking in _bookings) {
      if (booking.id == bookingId) return booking;
    }
    return null;
  }

  @override
  Future<String> createBooking(RequestModel booking) async {
    _sequence += 1;
    final id = booking.id.isEmpty ? 'bk_$_sequence' : booking.id;
    final now = DateTime.now();
    _bookings.insert(
      0,
      RequestModel(
        id: id,
        userId: booking.userId,
        userName: booking.userName,
        technicianId: booking.technicianId,
        technicianName: booking.technicianName,
        technicianPhotoUrl: booking.technicianPhotoUrl,
        categoryId: booking.categoryId,
        categoryName: booking.categoryName,
        serviceType: booking.serviceType,
        description: booking.description,
        address: booking.address,
        timeSlot: booking.timeSlot,
        photos: booking.photos,
        estimatedPrice: booking.estimatedPrice,
        status: BookingStatus.pending,
        scheduledDate: booking.scheduledDate,
        createdAt: now,
        updatedAt: now,
      ),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    final index = _bookings.indexWhere((booking) => booking.id == bookingId);
    if (index < 0) return;
    _bookings[index] = _bookings[index]
        .copyWith(status: status, updatedAt: DateTime.now());
    _changes.add(null);
  }

  @override
  Future<void> cancelBooking(String bookingId) =>
      updateStatus(bookingId, BookingStatus.cancelled);
}

class MockDeliveryRepository implements DeliveryRepository {
  MockDeliveryRepository({List<DeliveryRequest>? deliveries})
      : _deliveries = List<DeliveryRequest>.of(deliveries ?? MockData.deliveries);

  final List<DeliveryRequest> _deliveries;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 2000;

  List<DeliveryRequest> _forUser(String userId) {
    final list =
        _deliveries.where((delivery) => delivery.userId == userId).toList();
    list.sort((a, b) {
      final aDate = a.createdAt ?? DateTime(2000);
      final bDate = b.createdAt ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });
    return List<DeliveryRequest>.unmodifiable(list);
  }

  @override
  Stream<List<DeliveryRequest>> watchMyDeliveries(String userId) async* {
    yield _forUser(userId);
    await for (final _ in _changes.stream) {
      yield _forUser(userId);
    }
  }

  @override
  Future<List<DeliveryRequest>> getMyDeliveries(String userId) async =>
      _forUser(userId);

  @override
  Future<DeliveryRequest?> getDelivery(String deliveryId) async {
    for (final delivery in _deliveries) {
      if (delivery.id == deliveryId) return delivery;
    }
    return null;
  }

  @override
  Future<String> createDelivery(DeliveryRequest request) async {
    _sequence += 1;
    final id = request.id.isEmpty ? 'dl_$_sequence' : request.id;
    final now = DateTime.now();
    _deliveries.insert(
      0,
      DeliveryRequest(
        id: id,
        userId: request.userId,
        requesterName: request.requesterName,
        technicianId: request.technicianId,
        technicianName: request.technicianName,
        itemDescription: request.itemDescription,
        itemCount: request.itemCount,
        pickupAddress: request.pickupAddress,
        dropoffAddress: request.dropoffAddress,
        contactPhone: request.contactPhone,
        notes: request.notes,
        fee: request.fee,
        status: DeliveryStatus.pending,
        scheduledAt: request.scheduledAt,
        createdAt: now,
        updatedAt: now,
      ),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> updateStatus(
    String deliveryId,
    DeliveryStatus status,
  ) async {
    final index = _deliveries.indexWhere((item) => item.id == deliveryId);
    if (index < 0) return;
    _deliveries[index] =
        _deliveries[index].copyWith(status: status, updatedAt: DateTime.now());
    _changes.add(null);
  }

  @override
  Future<void> cancelDelivery(String deliveryId) =>
      updateStatus(deliveryId, DeliveryStatus.cancelled);
}
