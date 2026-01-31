import 'package:flutter/material.dart';
import '../data/models/message_model.dart';
import '../data/repositories/chat_repository.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatRepository _chatRepository = ChatRepository();

  List<ChatRoom> _chatRooms = [];
  List<MessageModel> _messages = [];
  ChatRoom? _currentChatRoom;
  Map<String, dynamic>? _otherUser;
  bool _isLoading = false;
  int _unreadCount = 0;
  String? _error;

  List<ChatRoom> get chatRooms => _chatRooms;
  List<MessageModel> get messages => _messages;
  ChatRoom? get currentChatRoom => _currentChatRoom;
  Map<String, dynamic>? get otherUser => _otherUser;
  bool get isLoading => _isLoading;
  int get unreadCount => _unreadCount;
  String? get error => _error;

  void loadUserChats(String userId) {
    _chatRepository.getUserChatRooms(userId).listen((rooms) {
      _chatRooms = rooms;
      notifyListeners();
    });

    _chatRepository.getUnreadCount(userId).listen((count) {
      _unreadCount = count;
      notifyListeners();
    });
  }

  Future<void> openChat(String currentUserId, String otherUserId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentChatRoom = await _chatRepository.getOrCreateChatRoom(
        currentUserId,
        otherUserId,
      );

      _otherUser = await _chatRepository.getUserInfo(otherUserId);

      _chatRepository.getMessages(_currentChatRoom!.id).listen((msgs) {
        _messages = msgs;
        notifyListeners();
      });

      await _chatRepository.markAsRead(_currentChatRoom!.id, currentUserId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage({
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String receiverId,
    required String message,
  }) async {
    if (_currentChatRoom == null || message.trim().isEmpty) return;

    try {
      await _chatRepository.sendMessage(
        chatRoomId: _currentChatRoom!.id,
        senderId: senderId,
        senderName: senderName,
        senderPhotoUrl: senderPhotoUrl,
        receiverId: receiverId,
        message: message.trim(),
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> searchUsers(String query, String currentUserId) async {
    return await _chatRepository.searchUsers(query, currentUserId);
  }

  void closeChat() {
    _currentChatRoom = null;
    _messages = [];
    _otherUser = null;
    notifyListeners();
  }
}
