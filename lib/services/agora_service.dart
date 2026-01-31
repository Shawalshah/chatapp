import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/constants/app_constants.dart';

class AgoraService {
  static final AgoraService _instance = AgoraService._internal();
  factory AgoraService() => _instance;
  AgoraService._internal();

  RtcEngine? _engine;
  bool _isInitialized = false;
  int? _localUid;
  final Set<int> _remoteUids = {};

  RtcEngine? get engine => _engine;
  bool get isInitialized => _isInitialized;
  int? get localUid => _localUid;
  Set<int> get remoteUids => _remoteUids;

  Function(int uid)? onUserJoined;
  Function(int uid)? onUserOffline;
  Function(RtcConnection connection, int elapsed)? onJoinChannelSuccess;
  Function(ErrorCodeType err, String msg)? onError;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      final cameraStatus = await Permission.camera.request();
      final micStatus = await Permission.microphone.request();

      if (cameraStatus != PermissionStatus.granted || 
          micStatus != PermissionStatus.granted) {
        debugPrint('Agora: Permissions not granted');
        return false;
      }

      _engine = createAgoraRtcEngine();
      await _engine!.initialize(RtcEngineContext(
        appId: AppConstants.agoraAppId,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ));

      _engine!.registerEventHandler(RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint('Agora: Joined channel ${connection.channelId}');
          _localUid = connection.localUid;
          onJoinChannelSuccess?.call(connection, elapsed);
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          debugPrint('Agora: Remote user $remoteUid joined');
          _remoteUids.add(remoteUid);
          onUserJoined?.call(remoteUid);
        },
        onUserOffline: (connection, remoteUid, reason) {
          debugPrint('Agora: Remote user $remoteUid left');
          _remoteUids.remove(remoteUid);
          onUserOffline?.call(remoteUid);
        },
        onError: (err, msg) {
          debugPrint('Agora Error: $err - $msg');
          onError?.call(err, msg);
        },
      ));

      await _engine!.enableVideo();
      await _engine!.enableAudio();

      _isInitialized = true;
      debugPrint('Agora: Initialized successfully');
      return true;
    } catch (e) {
      debugPrint('Agora: Initialize error - $e');
      return false;
    }
  }

  Future<void> startBroadcast({
    required String channelName,
    int uid = 0,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _engine!.startPreview();

    await _engine!.joinChannel(
      token: '',
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );
  }

  Future<void> joinAsViewer({
    required String channelName,
    int uid = 0,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    await _engine!.setClientRole(role: ClientRoleType.clientRoleAudience);

    await _engine!.joinChannel(
      token: '',
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
        publishCameraTrack: false,
        publishMicrophoneTrack: false,
        clientRoleType: ClientRoleType.clientRoleAudience,
      ),
    );
  }

  Future<void> leaveChannel() async {
    _remoteUids.clear();
    await _engine?.stopPreview();
    await _engine?.leaveChannel();
  }

  Future<void> dispose() async {
    await leaveChannel();
    await _engine?.release();
    _engine = null;
    _isInitialized = false;
  }

  Future<void> toggleMute(bool muted) async {
    await _engine?.muteLocalAudioStream(muted);
  }

  Future<void> toggleCamera(bool disabled) async {
    await _engine?.muteLocalVideoStream(disabled);
  }

  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }

  Future<void> enableBeautyEffect(bool enabled) async {
    await _engine?.setBeautyEffectOptions(
      enabled: enabled,
      options: const BeautyOptions(
        lighteningContrastLevel: LighteningContrastLevel.lighteningContrastNormal,
        lighteningLevel: 0.7,
        smoothnessLevel: 0.5,
        rednessLevel: 0.1,
      ),
    );
  }
}
