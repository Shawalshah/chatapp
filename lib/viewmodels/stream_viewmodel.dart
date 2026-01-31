import 'package:flutter/material.dart';
import '../data/models/stream_model.dart';
import '../data/repositories/stream_repository.dart';

class StreamViewModel extends ChangeNotifier {
  final StreamRepository _streamRepository = StreamRepository();

  List<StreamModel> _liveStreams = [];
  List<StreamModel> _upcomingStreams = [];
  StreamModel? _currentStream;
  List<ChatMessage> _chatMessages = [];
  bool _isLoading = true;
  bool _isJoined = false;
  bool _isMuted = false;
  String? _error;

  List<StreamModel> get liveStreams => _liveStreams;
  List<StreamModel> get upcomingStreams => _upcomingStreams;
  StreamModel? get currentStream => _currentStream;
  List<ChatMessage> get chatMessages => _chatMessages;
  bool get isLoading => _isLoading;
  bool get isJoined => _isJoined;
  bool get isMuted => _isMuted;
  String? get error => _error;

  StreamViewModel() {
    _init();
  }

  void _init() {
    _streamRepository.getLiveStreams().listen((streams) {
      _liveStreams = streams;
      _isLoading = false;
      notifyListeners();
    });

    _streamRepository.getUpcomingStreams().listen((streams) {
      _upcomingStreams = streams;
      notifyListeners();
    });
  }

  Future<void> joinStream(StreamModel stream) async {
    _currentStream = stream;
    _isJoined = true;
    notifyListeners();

    await _streamRepository.incrementViewerCount(stream.id);

    _streamRepository.getStreamChat(stream.id).listen((messages) {
      _chatMessages = messages;
      notifyListeners();
    });
  }

  Future<void> leaveStream() async {
    if (_currentStream != null) {
      await _streamRepository.decrementViewerCount(_currentStream!.id);
    }

    _isJoined = false;
    _currentStream = null;
    _chatMessages = [];
    notifyListeners();
  }

  Future<void> sendMessage({
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String message,
  }) async {
    if (_currentStream == null) return;

    await _streamRepository.sendChatMessage(
      streamId: _currentStream!.id,
      oddsId: userId,
      userName: userName,
      userPhotoUrl: userPhotoUrl,
      message: message,
    );
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    notifyListeners();
  }
}
