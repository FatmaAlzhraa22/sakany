
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/message_model.dart';
import '../../data/repositories/message_repository.dart';

abstract class MessageState {}

class MessageInitial extends MessageState {}

class MessageLoading extends MessageState {}

class MessagesLoaded extends MessageState {
  final List<MessageModel> messages;

  MessagesLoaded(this.messages);
}

class MessageError extends MessageState {
  final String message;

  MessageError(this.message);
}

class MessageCubit extends Cubit<MessageState> {
  final MessageRepository _repository;

  MessageCubit(this._repository) : super(MessageInitial());

  Future<void> fetchMessages(String chatId) async {
    emit(MessageLoading());

    try {
      final messages = await _repository.getMessages(chatId);
      emit(MessagesLoaded(messages));
    } catch (e) {
      emit(MessageError(e.toString()));
    }
  }

  Future<void> sendMessage(MessageModel message) async {
    try {
      await _repository.sendMessage(message);
      await fetchMessages(message.chatId);
    } catch (e) {
      emit(MessageError(e.toString()));
    }
  }

  Future<void> markAsRead(String messageId, String chatId) async {
    try {
      await _repository.markAsRead(messageId);
      await fetchMessages(chatId);
    } catch (e) {
      emit(MessageError(e.toString()));
    }
  }
}
