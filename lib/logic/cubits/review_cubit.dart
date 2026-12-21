
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/review_model.dart';
import '../../data/repositories/review_repository.dart';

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

class ReviewCubit extends Cubit<ReviewState> {
  final ReviewRepository _repository;

  ReviewCubit(this._repository) : super(ReviewInitial());

  Future<void> fetchReviews(String technicianId) async {
    emit(ReviewLoading());

    try {
      final reviews =
          await _repository.getTechnicianReviews(technicianId);

      final average =
          await _repository.getAverageRating(technicianId);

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
