import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_utils.dart';

/// حالة طلب التوصيل.
enum DeliveryStatus {
  pending,
  accepted,
  pickedUp,
  delivered,
  cancelled;

  String get label => switch (this) {
        DeliveryStatus.pending => 'قيد الانتظار',
        DeliveryStatus.accepted => 'مقبول',
        DeliveryStatus.pickedUp => 'تم الاستلام',
        DeliveryStatus.delivered => 'تم التوصيل',
        DeliveryStatus.cancelled => 'ملغي',
      };

  int get stepIndex => switch (this) {
        DeliveryStatus.pending => 0,
        DeliveryStatus.accepted => 1,
        DeliveryStatus.pickedUp => 2,
        DeliveryStatus.delivered => 3,
        DeliveryStatus.cancelled => 0,
      };

  bool get isClosed =>
      this == DeliveryStatus.delivered || this == DeliveryStatus.cancelled;

  static DeliveryStatus fromName(Object? value) {
    final name = value?.toString();
    return DeliveryStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => DeliveryStatus.pending,
    );
  }
}

/// طلب توصيل (قطع غيار أو أغراض). مستند deliveryRequests/{id} في Firestore.
class DeliveryRequest {
  const DeliveryRequest({
    required this.id,
    required this.userId,
    this.requesterName = '',
    this.technicianId,
    this.technicianName = '',
    this.itemDescription = '',
    this.itemCount = 1,
    this.pickupAddress = '',
    this.dropoffAddress = '',
    this.contactPhone = '',
    this.notes = '',
    this.fee = 0,
    this.status = DeliveryStatus.pending,
    this.scheduledAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;

  /// uid صاحب الطلب.
  final String userId;
  final String requesterName;

  /// الفني المسؤول عن التوصيل (اختياري).
  final String? technicianId;
  final String technicianName;
  final String itemDescription;
  final int itemCount;
  final String pickupAddress;
  final String dropoffAddress;
  final String contactPhone;
  final String notes;
  final double fee;
  final DeliveryStatus status;
  final DateTime? scheduledAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory DeliveryRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return DeliveryRequest.fromMap(
      doc.data() ?? const <String, dynamic>{},
      id: doc.id,
    );
  }

  factory DeliveryRequest.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return DeliveryRequest(
      id: id.isEmpty ? stringFrom(data['id']) : id,
      userId: stringFrom(data['userId']),
      requesterName: stringFrom(data['requesterName']),
      technicianId: stringFrom(data['technicianId']).isEmpty
          ? null
          : stringFrom(data['technicianId']),
      technicianName: stringFrom(data['technicianName']),
      itemDescription: stringFrom(data['itemDescription']),
      itemCount: intFrom(data['itemCount'], fallback: 1),
      pickupAddress: stringFrom(data['pickupAddress']),
      dropoffAddress: stringFrom(data['dropoffAddress']),
      contactPhone: stringFrom(data['contactPhone']),
      notes: stringFrom(data['notes']),
      fee: doubleFrom(data['fee']),
      status: DeliveryStatus.fromName(data['status']),
      scheduledAt: dateFrom(data['scheduledAt']),
      createdAt: dateFrom(data['createdAt']),
      updatedAt: dateFrom(data['updatedAt']),
    );
  }

  Map<String, Object?> toFirestore() {
    return <String, Object?>{
      'userId': userId,
      'requesterName': requesterName,
      'technicianId': technicianId,
      'technicianName': technicianName,
      'itemDescription': itemDescription,
      'itemCount': itemCount,
      'pickupAddress': pickupAddress,
      'dropoffAddress': dropoffAddress,
      'contactPhone': contactPhone,
      'notes': notes,
      'fee': fee,
      'status': status.name,
      'scheduledAt':
          scheduledAt == null ? null : Timestamp.fromDate(scheduledAt!),
      'createdAt':
          createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  DeliveryRequest copyWith({
    String? requesterName,
    String? technicianId,
    String? technicianName,
    String? itemDescription,
    int? itemCount,
    String? pickupAddress,
    String? dropoffAddress,
    String? contactPhone,
    String? notes,
    double? fee,
    DeliveryStatus? status,
    DateTime? scheduledAt,
    DateTime? updatedAt,
  }) {
    return DeliveryRequest(
      id: id,
      userId: userId,
      requesterName: requesterName ?? this.requesterName,
      technicianId: technicianId ?? this.technicianId,
      technicianName: technicianName ?? this.technicianName,
      itemDescription: itemDescription ?? this.itemDescription,
      itemCount: itemCount ?? this.itemCount,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      dropoffAddress: dropoffAddress ?? this.dropoffAddress,
      contactPhone: contactPhone ?? this.contactPhone,
      notes: notes ?? this.notes,
      fee: fee ?? this.fee,
      status: status ?? this.status,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
