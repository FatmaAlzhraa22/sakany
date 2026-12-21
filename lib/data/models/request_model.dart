import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_utils.dart';

/// حالة طلب الخدمة.
enum BookingStatus {
  pending,
  accepted,
  onTheWay,
  completed,
  cancelled;

  String get label => switch (this) {
        BookingStatus.pending => 'قيد الانتظار',
        BookingStatus.accepted => 'مقبول',
        BookingStatus.onTheWay => 'في الطريق',
        BookingStatus.completed => 'مكتمل',
        BookingStatus.cancelled => 'ملغي',
      };

  /// خطوة الطلب في شريط الحالة (0 = اتبعت).
  int get stepIndex => switch (this) {
        BookingStatus.pending => 0,
        BookingStatus.accepted => 1,
        BookingStatus.onTheWay => 2,
        BookingStatus.completed => 3,
        BookingStatus.cancelled => 0,
      };

  bool get isClosed =>
      this == BookingStatus.completed || this == BookingStatus.cancelled;

  static BookingStatus fromName(Object? value) {
    final name = value?.toString();
    return BookingStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => BookingStatus.pending,
    );
  }
}

/// حجز خدمة (طلب مساعدة من فني). مستند bookings/{id} في Firestore.
class RequestModel {
  const RequestModel({
    required this.id,
    required this.userId,
    required this.technicianId,
    required this.categoryId,
    this.userName = '',
    this.technicianName = '',
    this.technicianPhotoUrl,
    this.categoryName = '',
    this.serviceType = '',
    this.description = '',
    this.address = '',
    this.timeSlot = '',
    this.photos = const <String>[],
    this.estimatedPrice = 0,
    this.status = BookingStatus.pending,
    this.scheduledDate,
    this.createdAt,
    this.updatedAt,
  });

  final String id;

  /// uid صاحب الطلب (اللي بيحجز).
  final String userId;
  final String technicianId;

  /// تصنيف الخدمة (plumbing / electricity / carpentry / delivery).
  final String categoryId;
  final String userName;
  final String technicianName;
  final String? technicianPhotoUrl;
  final String categoryName;
  final String serviceType;
  final String description;
  final String address;
  final String timeSlot;
  final List<String> photos;
  final double estimatedPrice;
  final BookingStatus status;
  final DateTime? scheduledDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPending => status == BookingStatus.pending;

  factory RequestModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return RequestModel.fromMap(doc.data() ?? const <String, dynamic>{}, id: doc.id);
  }

  factory RequestModel.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return RequestModel(
      id: id.isEmpty ? stringFrom(data['id']) : id,
      userId: stringFrom(data['userId']),
      technicianId: stringFrom(data['technicianId']),
      categoryId: stringFrom(data['categoryId']),
      userName: stringFrom(data['userName']),
      technicianName: stringFrom(data['technicianName']),
      technicianPhotoUrl: stringFrom(data['technicianPhotoUrl']).isEmpty
          ? null
          : stringFrom(data['technicianPhotoUrl']),
      categoryName: stringFrom(data['categoryName']),
      serviceType: stringFrom(data['serviceType']),
      description: stringFrom(data['description']),
      address: stringFrom(data['address']),
      timeSlot: stringFrom(data['timeSlot']),
      photos: stringListFrom(data['photos']),
      estimatedPrice: doubleFrom(data['estimatedPrice']),
      status: BookingStatus.fromName(data['status']),
      scheduledDate: dateFrom(data['scheduledDate']),
      createdAt: dateFrom(data['createdAt']),
      updatedAt: dateFrom(data['updatedAt']),
    );
  }

  Map<String, Object?> toFirestore() {
    return <String, Object?>{
      'userId': userId,
      'technicianId': technicianId,
      'categoryId': categoryId,
      'userName': userName,
      'technicianName': technicianName,
      'technicianPhotoUrl': technicianPhotoUrl,
      'categoryName': categoryName,
      'serviceType': serviceType,
      'description': description,
      'address': address,
      'timeSlot': timeSlot,
      'photos': photos,
      'estimatedPrice': estimatedPrice,
      'status': status.name,
      'scheduledDate':
          scheduledDate == null ? null : Timestamp.fromDate(scheduledDate!),
      'createdAt':
          createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  RequestModel copyWith({
    String? technicianId,
    String? categoryId,
    String? technicianName,
    String? technicianPhotoUrl,
    String? categoryName,
    String? serviceType,
    String? description,
    String? address,
    String? timeSlot,
    List<String>? photos,
    double? estimatedPrice,
    BookingStatus? status,
    DateTime? scheduledDate,
    DateTime? updatedAt,
  }) {
    return RequestModel(
      id: id,
      userId: userId,
      technicianId: technicianId ?? this.technicianId,
      categoryId: categoryId ?? this.categoryId,
      userName: userName,
      technicianName: technicianName ?? this.technicianName,
      technicianPhotoUrl: technicianPhotoUrl ?? this.technicianPhotoUrl,
      categoryName: categoryName ?? this.categoryName,
      serviceType: serviceType ?? this.serviceType,
      description: description ?? this.description,
      address: address ?? this.address,
      timeSlot: timeSlot ?? this.timeSlot,
      photos: photos ?? this.photos,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      status: status ?? this.status,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
