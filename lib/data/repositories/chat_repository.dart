import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _chatRoomsRef => _firestore.collection('chat_rooms');

  // Get or create chat room between two users
  Future<ChatRoom> getOrCreateChatRoom(String userId1, String userId2) async {
    final participants = [userId1, userId2]..sort();
    final roomId = '${participants[0]}_${participants[1]}';

    final doc = await _chatRoomsRef.doc(roomId).get();

    if (doc.exists) {
      return ChatRoom.fromFirestore(doc);
    }

    final chatRoom = ChatRoom(
      id: roomId,
      participants: participants,
      createdAt: DateTime.now(),
    );

    await _chatRoomsRef.doc(roomId).set(chatRoom.toFirestore());
    return chatRoom;
  }

  // Get user's chat rooms
  Stream<List<ChatRoom>> getUserChatRooms(String userId) {
    return _chatRoomsRef
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatRoom.fromFirestore(doc))
            .toList());
  }

  // Send a message
  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String receiverId,
    required String message,
    MessageType type = MessageType.text,
    String? mediaUrl,
  }) async {
    final messageDoc = MessageModel(
      id: '',
      senderId: senderId,
      senderName: senderName,
      senderPhotoUrl: senderPhotoUrl,
      receiverId: receiverId,
      message: message,
      type: type,
      createdAt: DateTime.now(),
      mediaUrl: mediaUrl,
    );

    await _chatRoomsRef
        .doc(chatRoomId)
        .collection('messages')
        .add(messageDoc.toFirestore());

    // Update chat room with last message
    await _chatRoomsRef.doc(chatRoomId).update({
      'lastMessage': message,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'unreadCount.$receiverId': FieldValue.increment(1),
    });
  }

  // Get messages for a chat room
  Stream<List<MessageModel>> getMessages(String chatRoomId) {
    return _chatRoomsRef
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  // Mark messages as read
  Future<void> markAsRead(String chatRoomId, String userId) async {
    await _chatRoomsRef.doc(chatRoomId).update({
      'unreadCount.$userId': 0,
    });
  }

  // Get unread message count for user
  Stream<int> getUnreadCount(String userId) {
    return _chatRoomsRef
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      int total = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final unreadCount = data['unreadCount'] as Map<String, dynamic>? ?? {};
        total += (unreadCount[userId] as int?) ?? 0;
      }
      return total;
    });
  }

  // Get user info for chat
  Future<Map<String, dynamic>?> getUserInfo(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  // Search users for new chat
  Future<List<Map<String, dynamic>>> searchUsers(String query, String currentUserId) async {
    final snapshot = await _firestore
        .collection('users')
        .where('displayName', isGreaterThanOrEqualTo: query)
        .where('displayName', isLessThanOrEqualTo: '$query\uf8ff')
        .limit(20)
        .get();

    return snapshot.docs
        .where((doc) => doc.id != currentUserId)
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();
  }
}
