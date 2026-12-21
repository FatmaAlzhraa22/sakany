
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/apartment_model.dart';

class ApartmentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a new apartment
  Future<void> addApartment(ApartmentModel apartment) async {
    await _firestore
        .collection('apartments')
        .doc(apartment.id)
        .set(apartment.toMap());
  }

  // Get apartment by ID
  Future<ApartmentModel?> getApartmentById(String apartmentId) async {
    final doc = await _firestore
        .collection('apartments')
        .doc(apartmentId)
        .get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return ApartmentModel.fromMap(doc.data()!, doc.id);
  }

  // Get all apartments
  Future<List<ApartmentModel>> getAllApartments() async {
    final snapshot = await _firestore
        .collection('apartments')
        .get();

    return snapshot.docs.map((doc) {
      return ApartmentModel.fromMap(doc.data(), doc.id);
    }).toList();
  }

  // Update apartment
  Future<void> updateApartment(ApartmentModel apartment) async {
    await _firestore
        .collection('apartments')
        .doc(apartment.id)
        .update(apartment.toMap());
  }

  // Delete apartment
  Future<void> deleteApartment(String apartmentId) async {
    await _firestore
        .collection('apartments')
        .doc(apartmentId)
        .delete();
  }
}
