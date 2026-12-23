import 'package:cloud_firestore/cloud_firestore.dart';

class ApartmentModel {
  final String id;
  final String ownerId;
  final String title;
  final String description;
  final String address;
  final String city;
  final double price;
  final int bedrooms;
  final int bathrooms;
  final int area;
  final List<String> images;
  final List<String> features;

  /// 'rent' أو 'sale'
  final String type;
  final bool isFurnished;
  final bool isAvailable;
  final DateTime? createdAt;

  const ApartmentModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.address,
    required this.city,
    required this.price,
    required this.bedrooms,
    required this.bathrooms,
    required this.images,
    this.area = 0,
    this.features = const [],
    this.type = 'rent',
    this.isFurnished = false,
    this.isAvailable = true,
    this.createdAt,
  });

  bool get isForSale => type == 'sale';

  factory ApartmentModel.fromMap(Map<String, dynamic> map, String documentId) {
    final date = map['createdAt'];

    return ApartmentModel(
      id: documentId,
      ownerId: map['ownerId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      bedrooms: (map['bedrooms'] as num?)?.toInt() ?? 0,
      bathrooms: (map['bathrooms'] as num?)?.toInt() ?? 0,
      area: (map['area'] as num?)?.toInt() ?? 0,
      images: List<String>.from(map['images'] ?? []),
      features: List<String>.from(map['features'] ?? []),
      type: map['type'] ?? 'rent',
      isFurnished: map['isFurnished'] ?? false,
      isAvailable: map['isAvailable'] ?? true,
      createdAt: date is Timestamp
          ? date.toDate()
          : date is DateTime
              ? date
              : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'title': title,
      'description': description,
      'address': address,
      'city': city,
      'price': price,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'area': area,
      'images': images,
      'features': features,
      'type': type,
      'isFurnished': isFurnished,
      'isAvailable': isAvailable,
      'createdAt': createdAt,
    };
  }
}
