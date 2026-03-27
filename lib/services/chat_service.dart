import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Send message
  Future<void> sendMessage(String senderId, String receiverId, String text, String itemId) async {
    final String chatRoomId = _getChatRoomId(senderId, receiverId, itemId);
    
    await _firestore.collection('chats').doc(chatRoomId).collection('messages').add({
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'itemId': itemId,
    });

    // Update last message in chat room metadata
    await _firestore.collection('chats').doc(chatRoomId).set({
      'lastMessage': text,
      'lastTimestamp': FieldValue.serverTimestamp(),
      'users': [senderId, receiverId],
      'itemId': itemId,
    }, SetOptions(merge: true));
  }

  // Get messages stream
  Stream<List<MessageModel>> getMessages(String senderId, String receiverId, String itemId) {
    final String chatRoomId = _getChatRoomId(senderId, receiverId, itemId);
    
    return _firestore
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => MessageModel.fromFirestore(doc)).toList();
    });
  }

  // Get user's active chats
  Stream<QuerySnapshot> getChatRooms(String userId) {
    return _firestore
        .collection('chats')
        .where('users', arrayContains: userId)
        .orderBy('lastTimestamp', descending: true)
        .snapshots();
  }

  String _getChatRoomId(String id1, String id2, String itemId) {
    List<String> ids = [id1, id2];
    ids.sort();
    return "${ids[0]}_${ids[1]}_$itemId";
  }
}
