
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/message_model.dart';

class MessageRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Send a message
  Future<void> sendMessage(MessageModel message) async {
    await _firestore
        .collection('messages')
        .doc(message.id)
        .set(message.toMap());
  }

  // Get messages for a chat
  //
  // الترتيب في Dart مش بـorderBy، عشان الرسايل القديمة اللي معندهاش
  // createdAt تفضل ظاهرة، وكمان من غير ما نحتاج composite index
  // (chatId + createdAt). الأقدم الأول، واللي ملهاش تاريخ في الآخر.
  Future<List<MessageModel>> getMessages(String chatId) async {
    final snapshot = await _firestore
        .collection('messages')
        .where('chatId', isEqualTo: chatId)
        .get();

    final messages = snapshot.docs.map((doc) {
      return MessageModel.fromMap(doc.data(), doc.id);
    }).toList();

    messages.sort((first, second) {
      final firstDate = first.createdAt;
      final secondDate = second.createdAt;
      if (firstDate == null && secondDate == null) return 0;
      if (firstDate == null) return 1;
      if (secondDate == null) return -1;
      return firstDate.compareTo(secondDate);
    });

    return messages;
  }

  // Mark a message as read
  Future<void> markAsRead(String messageId) async {
    await _firestore
        .collection('messages')
        .doc(messageId)
        .update({'isRead': true});
  }
}
