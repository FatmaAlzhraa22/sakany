import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/review_model.dart';
import '../../data/repositories/technician_repository.dart';

abstract class ReviewState {}

class ReviewInitial extends ReviewState {}

class ReviewLoading extends ReviewState {}

class ReviewsLoaded extends ReviewState {
  final List<ReviewModel> reviews;
  final double averageRating;

  ReviewsLoaded(this.reviews, this.averageRating);
}

class ReviewError extends ReviewState {
  final String message;

  ReviewError(this.message);
}

/// بيلف حوالين TechnicianRepository (نفس مصدر تقييمات الفني في الشاشات).
class ReviewCubit extends Cubit<ReviewState> {
  final TechnicianRepository _repository;

  ReviewCubit(this._repository) : super(ReviewInitial());

  Future<void> fetchReviews(String technicianId) async {
    emit(ReviewLoading());

    try {
      final reviews = await _repository.watchReviews(technicianId).first;
      final average = reviews.isEmpty
          ? 0.0
          : reviews.map((review) => review.rating).reduce((a, b) => a + b) /
              reviews.length;

      emit(ReviewsLoaded(reviews, average));
    } catch (e) {
      emit(ReviewError(e.toString()));
    }
  }

  Future<void> addReview(ReviewModel review) async {
    try {
      await _repository.addReview(review);
      await fetchReviews(review.technicianId);
    } catch (e) {
      emit(ReviewError(e.toString()));
    }
  }
}
