import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

/// عقد الوصول لبيانات المستخدمين. collection: users
abstract class UserRepository {
  Future<UserModel?> getUser(String userId);

  Stream<UserModel?> watchUser(String userId);

  Future<void> saveUser(UserModel user);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  @override
  Future<UserModel?> getUser(String userId) async {
    final doc = await _users.doc(userId).get();
    return doc.exists ? UserModel.fromFirestore(doc) : null;
  }

  @override
  Stream<UserModel?> watchUser(String userId) {
    return _users
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  @override
  Future<void> saveUser(UserModel user) async {
    final data = user.toFirestore();
    if (user.createdAt == null) data.remove('createdAt');
    await _users.doc(user.id).set(data, SetOptions(merge: true));
  }
}
