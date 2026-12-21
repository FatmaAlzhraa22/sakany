
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/request_model.dart';
import '../../data/repositories/request_repository.dart';

abstract class RequestState {}

class RequestInitial extends RequestState {}

class RequestLoading extends RequestState {}

class RequestsLoaded extends RequestState {
  final List<RequestModel> requests;

  RequestsLoaded(this.requests);
}

class RequestError extends RequestState {
  final String message;

  RequestError(this.message);
}

class RequestCubit extends Cubit<RequestState> {
  final RequestRepository _repository;

  RequestCubit(this._repository) : super(RequestInitial());

  Future<void> fetchRequests() async {
    emit(RequestLoading());

    try {
      final requests = await _repository.getAllRequests();
      emit(RequestsLoaded(requests));
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  Future<void> addRequest(RequestModel request) async {
    try {
      await _repository.addRequest(request);
      await fetchRequests();
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  Future<void> updateRequest(RequestModel request) async {
    try {
      await _repository.updateRequest(request);
      await fetchRequests();
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  Future<void> deleteRequest(String requestId) async {
    try {
      await _repository.deleteRequest(requestId);
      await fetchRequests();
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }
}
