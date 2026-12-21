
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/apartment_model.dart';
import '../../data/repositories/apartment_repository.dart';

abstract class ApartmentState {}

class ApartmentInitial extends ApartmentState {}

class ApartmentLoading extends ApartmentState {}

class ApartmentsLoaded extends ApartmentState {
  final List<ApartmentModel> apartments;

  ApartmentsLoaded(this.apartments);
}

class ApartmentError extends ApartmentState {
  final String message;

  ApartmentError(this.message);
}

class ApartmentCubit extends Cubit<ApartmentState> {
  final ApartmentRepository _repository;

  ApartmentCubit(this._repository) : super(ApartmentInitial());

  Future<void> fetchApartments() async {
    emit(ApartmentLoading());

    try {
      final apartments = await _repository.getAllApartments();
      emit(ApartmentsLoaded(apartments));
    } catch (e) {
      emit(ApartmentError(e.toString()));
    }
  }

  Future<void> addApartment(ApartmentModel apartment) async {
    try {
      await _repository.addApartment(apartment);
      await fetchApartments();
    } catch (e) {
      emit(ApartmentError(e.toString()));
    }
  }

  Future<void> updateApartment(ApartmentModel apartment) async {
    try {
      await _repository.updateApartment(apartment);
      await fetchApartments();
    } catch (e) {
      emit(ApartmentError(e.toString()));
    }
  }

  Future<void> deleteApartment(String apartmentId) async {
    try {
      await _repository.deleteApartment(apartmentId);
      await fetchApartments();
    } catch (e) {
      emit(ApartmentError(e.toString()));
    }
  }
}
