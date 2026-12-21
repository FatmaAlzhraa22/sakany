import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_utils.dart';

/// دور المستخدم في التطبيق.
enum UserRole {
  user,
  technician,
  admin;

  static UserRole fromName(Object? value) {
    final name = value?.toString();
    return UserRole.values.firstWhere(
      (role) => role.name == name,
      orElse: () => UserRole.user,
    );
  }
}

/// مستخدم التطبيق (صاحب الشقة أو الفني).
/// مستند users/{id} في Firestore.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.role = UserRole.user,
    this.technicianId,
    this.photoUrl,
    this.address = '',
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;

  /// لو المستخدم عنده بروفايل فني (technicians/{technicianId}).
  final String? technicianId;
  final String? photoUrl;
  final String address;
  final DateTime? createdAt;

  bool get isTechnician => role == UserRole.technician && technicianId != null;

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return UserModel.fromMap(data, id: doc.id);
  }

  factory UserModel.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return UserModel(
      id: id.isEmpty ? stringFrom(data['id']) : id,
      name: stringFrom(data['name'], fallback: 'مستخدم سكني'),
      email: stringFrom(data['email']),
      phone: stringFrom(data['phone']),
      role: UserRole.fromName(data['role']),
      technicianId: stringFrom(data['technicianId']).isEmpty
          ? null
          : stringFrom(data['technicianId']),
      photoUrl: stringFrom(data['photoUrl']).isEmpty
          ? null
          : stringFrom(data['photoUrl']),
      address: stringFrom(data['address']),
      createdAt: dateFrom(data['createdAt']),
    );
  }

  Map<String, Object?> toFirestore() {
    return <String, Object?>{
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.name,
      'technicianId': technicianId,
      'photoUrl': photoUrl,
      'address': address,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? technicianId,
    String? photoUrl,
    String? address,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      technicianId: technicianId ?? this.technicianId,
      photoUrl: photoUrl ?? this.photoUrl,
      address: address ?? this.address,
      createdAt: createdAt,
    );
  }
}
