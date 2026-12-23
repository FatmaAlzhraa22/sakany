import 'package:cloud_firestore/cloud_firestore.dart';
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

/// بيلف حوالين ApartmentRepository (collection: apartments في Firestore).
class ApartmentCubit extends Cubit<ApartmentState> {
  final ApartmentRepository _repository;

  ApartmentCubit(this._repository) : super(ApartmentInitial());

  Future<void> fetchApartments() async {
    emit(ApartmentLoading());

    try {
      final apartments = await _repository.getAllApartments();
      if (!isClosed) emit(ApartmentsLoaded(apartments));
    } catch (e) {
      if (!isClosed) emit(ApartmentError(apartmentMessageFor(e)));
    }
  }

  Future<void> addApartment(ApartmentModel apartment) async {
    try {
      await _repository.addApartment(apartment);
      await fetchApartments();
    } catch (e) {
      if (!isClosed) emit(ApartmentError(apartmentMessageFor(e)));
    }
  }

  Future<void> updateApartment(ApartmentModel apartment) async {
    try {
      await _repository.updateApartment(apartment);
      await fetchApartments();
    } catch (e) {
      if (!isClosed) emit(ApartmentError(apartmentMessageFor(e)));
    }
  }

  Future<void> deleteApartment(String apartmentId) async {
    try {
      await _repository.deleteApartment(apartmentId);
      await fetchApartments();
    } catch (e) {
      if (!isClosed) emit(ApartmentError(apartmentMessageFor(e)));
    }
  }
}

/// بيترجم أخطاء Firestore لرسائل عربية مفهومة.
String apartmentMessageFor(Object error) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'مش مسموح نقرأ الشقق دلوقتي. '
            'اتأكدي إن قواعد Firestore اتنشرت على المشروع.';
      case 'unavailable':
      case 'network-request-failed':
        return 'مفيش اتصال بالإنترنت. اتأكدي من الشبكة وجرّبي تاني.';
      case 'not-found':
        return 'الشقة دي مش موجودة.';
    }
  }
  return 'حصلت مشكلة في تحميل الشقق. جرّبي تاني.';
}
