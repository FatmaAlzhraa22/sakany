
import 'package:cloud_firestore/cloud_firestore.dart';

class RequestModel {
  final String id;
  final String userId;
  final String technicianId;
  final String serviceType;
  final String description;
  final String address;
  final double? price;
  final String status;
  final DateTime? createdAt;

  const RequestModel({
    required this.id,
    required this.userId,
    required this.technicianId,
    required this.serviceType,
    required this.description,
    required this.address,
    this.price,
    this.status = 'pending',
    this.createdAt,
  });

  factory RequestModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    final date = map['createdAt'];

    return RequestModel(
      id: documentId,
      userId: map['userId'] ?? '',
      technicianId: map['technicianId'] ?? '',
      serviceType: map['serviceType'] ?? '',
      description: map['description'] ?? '',
      address: map['address'] ?? '',
      price: (map['price'] as num?)?.toDouble(),
      status: map['status'] ?? 'pending',
      createdAt: date is Timestamp
          ? date.toDate()
          : date is DateTime
              ? date
              : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'technicianId': technicianId,
      'serviceType': serviceType,
      'description': description,
      'address': address,
      'price': price,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
