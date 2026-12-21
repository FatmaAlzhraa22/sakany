
import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String userId;
  final String technicianId;
  final String requestId;
  final double rating;
  final String comment;
  final DateTime? createdAt;

  const ReviewModel({
    required this.id,
    required this.userId,
    required this.technicianId,
    required this.requestId,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory ReviewModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    final date = map['createdAt'];

    return ReviewModel(
      id: documentId,
      userId: map['userId'] ?? '',
      technicianId: map['technicianId'] ?? '',
      requestId: map['requestId'] ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      comment: map['comment'] ?? '',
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
      'requestId': requestId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }
}
