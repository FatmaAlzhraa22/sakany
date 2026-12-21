import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_utils.dart';

/// تقييم فني بعد تنفيذ خدمة. مستند reviews/{id} في Firestore.
class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.technicianId,
    this.bookingId,
    this.userId = '',
    this.userName = '',
    this.rating = 0,
    this.comment = '',
    this.createdAt,
  });

  final String id;
  final String technicianId;
  final String? bookingId;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime? createdAt;

  /// النص اللي بيظهر تحت التقييم (مثلاً "قبل يومين").
  String get whenText {
    final date = createdAt;
    if (date == null) return '';
    final days = DateTime.now().difference(date).inDays;
    if (days <= 0) return 'اليوم';
    if (days == 1) return 'قبل يوم';
    if (days < 7) return 'قبل $days أيام';
    if (days < 30) return 'قبل ${(days / 7).floor()} أسابيع';
    if (days < 365) return 'قبل ${(days / 30).floor()} شهور';
    return 'قبل ${(days / 365).floor()} سنة';
  }

  factory ReviewModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return ReviewModel.fromMap(doc.data() ?? const <String, dynamic>{}, id: doc.id);
  }

  factory ReviewModel.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return ReviewModel(
      id: id.isEmpty ? stringFrom(data['id']) : id,
      technicianId: stringFrom(data['technicianId']),
      bookingId: stringFrom(data['bookingId']).isEmpty
          ? null
          : stringFrom(data['bookingId']),
      userId: stringFrom(data['userId']),
      userName: stringFrom(data['userName']),
      rating: doubleFrom(data['rating']),
      comment: stringFrom(data['comment']),
      createdAt: dateFrom(data['createdAt']),
    );
  }

  Map<String, Object?> toFirestore() {
    return <String, Object?>{
      'technicianId': technicianId,
      'bookingId': bookingId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'createdAt':
          createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
    };
  }

  ReviewModel copyWith({
    String? bookingId,
    String? userId,
    String? userName,
    double? rating,
    String? comment,
    DateTime? createdAt,
  }) {
    return ReviewModel(
      id: id,
      technicianId: technicianId,
      bookingId: bookingId ?? this.bookingId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
