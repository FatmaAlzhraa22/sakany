
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/review_model.dart';

class ReviewRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a new review
  Future<void> addReview(ReviewModel review) async {
    await _firestore
        .collection('reviews')
        .doc(review.id)
        .set(review.toMap());
  }

  // Get all reviews for a technician
  Future<List<ReviewModel>> getTechnicianReviews(
    String technicianId,
  ) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('technicianId', isEqualTo: technicianId)
        .get();

    return snapshot.docs.map((doc) {
      return ReviewModel.fromMap(doc.data(), doc.id);
    }).toList();
  }

  // Calculate technician average rating
  Future<double> getAverageRating(String technicianId) async {
    final reviews = await getTechnicianReviews(technicianId);

    if (reviews.isEmpty) {
      return 0.0;
    }

    final ratingTotal = reviews.fold<double>(
      0.0,
      (runningTotal, review) => runningTotal + review.rating,
    );

    return ratingTotal / reviews.length;
  }
}
