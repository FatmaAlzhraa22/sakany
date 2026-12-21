
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/request_model.dart';

class RequestRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a new service request
  Future<void> addRequest(RequestModel request) async {
    await _firestore
        .collection('requests')
        .doc(request.id)
        .set(request.toMap());
  }

  // Get request by ID
  Future<RequestModel?> getRequestById(String requestId) async {
    final doc = await _firestore
        .collection('requests')
        .doc(requestId)
        .get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return RequestModel.fromMap(doc.data()!, doc.id);
  }

  // Get all requests
  Future<List<RequestModel>> getAllRequests() async {
    final snapshot = await _firestore
        .collection('requests')
        .get();

    return snapshot.docs.map((doc) {
      return RequestModel.fromMap(doc.data(), doc.id);
    }).toList();
  }

  // Update request
  Future<void> updateRequest(RequestModel request) async {
    await _firestore
        .collection('requests')
        .doc(request.id)
        .update(request.toMap());
  }

  // Delete request
  Future<void> deleteRequest(String requestId) async {
    await _firestore
        .collection('requests')
        .doc(requestId)
        .delete();
  }
}
