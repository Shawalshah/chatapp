import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../data/models/live_stream_model.dart';
import '../data/repositories/live_repository.dart';
import '../services/agora_service.dart';

class LiveViewModel extends ChangeNotifier {
  final LiveRepository _liveRepository = LiveRepository();
  final AgoraService _agoraService = AgoraService();

  List<LiveStreamModel> _liveStreams = [];
  LiveStreamModel? _currentStream;
  List<LiveComment> _comments = [];
  bool _isLoading = true;
  bool _isBroadcasting = false;
  bool _isJoined = false;
  bool _isMuted = false;
  bool _isCameraOff = false;
  String? _error;
  int? _remoteUid;

  List<LiveStreamModel> get liveStreams => _liveStreams;
  LiveStreamModel? get currentStream => _currentStream;
  List<LiveComment> get comments => _comments;
  bool get isLoading => _isLoading;
  bool get isBroadcasting => _isBroadcasting;
  bool get isJoined => _isJoined;
  bool get isMuted => _isMuted;
  bool get isCameraOff => _isCameraOff;
  String? get error => _error;
  int? get remoteUid => _remoteUid;
  RtcEngine? get engine => _agoraService.engine;

  LiveViewModel() {
    _init();
  }

  void _init() {
    _liveRepository.getLiveStreams().listen((streams) {
      _liveStreams = streams;
      _isLoading = false;
      notifyListeners();
    });
  }

  // Start broadcasting as host
  Future<LiveStreamModel?> startBroadcast({
    required String oddsId,
    required String hostName,
    String? hostPhotoUrl,
    String? title,
    String? description,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Create live stream in Firestore
      final stream = await _liveRepository.createLiveStream(
        oddsId: oddsId,
        hostName: hostName,
        hostPhotoUrl: hostPhotoUrl,
        title: title,
        description: description,
      );

      _currentStream = stream;

      // Setup Agora callbacks
      _agoraService.onUserJoined = (uid) {
        _remoteUid = uid;
        notifyListeners();
      };

      _agoraService.onUserOffline = (uid) {
        if (_remoteUid == uid) {
          _remoteUid = null;
          notifyListeners();
        }
      };

      // Start Agora broadcast
      await _agoraService.startBroadcast(channelName: stream.channelName);

      _isBroadcasting = true;
      _isJoined = true;
      _isLoading = false;
      notifyListeners();

      // Listen to comments
      _liveRepository.getComments(stream.id).listen((comments) {
        _comments = comments;
        notifyListeners();
      });

      return stream;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Stop broadcasting
  Future<void> stopBroadcast() async {
    if (_currentStream != null) {
      await _liveRepository.endLiveStream(_currentStream!.id);
      await _agoraService.leaveChannel();
      
      _currentStream = null;
      _isBroadcasting = false;
      _isJoined = false;
      _comments = [];
      notifyListeners();
    }
  }

  // Join as viewer
  Future<void> joinStream(LiveStreamModel stream) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _currentStream = stream;

      // Setup Agora callbacks
      _agoraService.onUserJoined = (uid) {
        _remoteUid = uid;
        notifyListeners();
      };

      _agoraService.onUserOffline = (uid) {
        if (_remoteUid == uid) {
          _remoteUid = null;
          notifyListeners();
        }
      };

      // Join as viewer
      await _agoraService.joinAsViewer(channelName: stream.channelName);
      await _liveRepository.incrementViewerCount(stream.id);

      _isJoined = true;
      _isLoading = false;
      notifyListeners();

      // Listen to comments
      _liveRepository.getComments(stream.id).listen((comments) {
        _comments = comments;
        notifyListeners();
      });

      // Watch stream for updates
      _liveRepository.watchLiveStream(stream.id).listen((updatedStream) {
        if (updatedStream != null) {
          _currentStream = updatedStream;
          notifyListeners();
        }
      });
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Leave stream as viewer
  Future<void> leaveStream() async {
    if (_currentStream != null && !_isBroadcasting) {
      await _liveRepository.decrementViewerCount(_currentStream!.id);
    }

    await _agoraService.leaveChannel();
    
    _currentStream = null;
    _isJoined = false;
    _remoteUid = null;
    _comments = [];
    notifyListeners();
  }

  // Send comment
  Future<void> sendComment({
    required String oddsId,
    required String userName,
    String? userPhotoUrl,
    required String message,
  }) async {
    if (_currentStream == null) return;

    await _liveRepository.sendComment(
      streamId: _currentStream!.id,
      oddsId: oddsId,
      userName: userName,
      userPhotoUrl: userPhotoUrl,
      message: message,
    );
  }

  // Toggle mute
  void toggleMute() {
    _isMuted = !_isMuted;
    _agoraService.toggleMute(_isMuted);
    notifyListeners();
  }

  // Toggle camera
  void toggleCamera() {
    _isCameraOff = !_isCameraOff;
    _agoraService.toggleCamera(_isCameraOff);
    notifyListeners();
  }

  // Switch camera
  void switchCamera() {
    _agoraService.switchCamera();
  }

  @override
  void dispose() {
    if (_isBroadcasting) {
      stopBroadcast();
    } else if (_isJoined) {
      leaveStream();
    }
    super.dispose();
  }
}
