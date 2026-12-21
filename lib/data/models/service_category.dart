import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_utils.dart';

/// تصنيف خدمة (سباكة، كهرباء، نجارة، توصيل...).
/// مستند serviceCategories/{id} في Firestore.
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    this.description = '',
    this.icon = 'build',
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String description;

  /// مفتاح أيقونة نصي (plumbing, electricity, carpentry, delivery...)
  /// الشاشات بتحوّله لـIconData.
  final String icon;
  final int sortOrder;
  final bool isActive;

  factory ServiceCategory.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ServiceCategory.fromMap(doc.data() ?? const <String, dynamic>{}, id: doc.id);
  }

  factory ServiceCategory.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return ServiceCategory(
      id: id.isEmpty ? stringFrom(data['id']) : id,
      name: stringFrom(data['name']),
      description: stringFrom(data['description']),
      icon: stringFrom(data['icon'], fallback: 'build'),
      sortOrder: intFrom(data['sortOrder']),
      isActive: boolFrom(data['isActive'], fallback: true),
    );
  }

  Map<String, Object?> toFirestore() {
    return <String, Object?>{
      'name': name,
      'description': description,
      'icon': icon,
      'sortOrder': sortOrder,
      'isActive': isActive,
    };
  }

  ServiceCategory copyWith({
    String? name,
    String? description,
    String? icon,
    int? sortOrder,
    bool? isActive,
  }) {
    return ServiceCategory(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }
}
