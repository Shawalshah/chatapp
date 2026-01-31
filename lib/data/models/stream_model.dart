import 'package:cloud_firestore/cloud_firestore.dart';

enum StreamStatus { scheduled, live, ended }

class StreamModel {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String teamId;
  final String teamName;
  final String teamLogoUrl;
  final String? eventId;
  final String channelName;
  final String? hostUid;
  final StreamStatus status;
  final int viewerCount;
  final DateTime scheduledAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final DateTime createdAt;

  StreamModel({
    required this.id,
    required this.title,
    this.description = '',
    this.thumbnailUrl = '',
    required this.teamId,
    required this.teamName,
    this.teamLogoUrl = '',
    this.eventId,
    required this.channelName,
    this.hostUid,
    this.status = StreamStatus.scheduled,
    this.viewerCount = 0,
    required this.scheduledAt,
    this.startedAt,
    this.endedAt,
    required this.createdAt,
  });

  factory StreamModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StreamModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      thumbnailUrl: data['thumbnailUrl'] ?? '',
      teamId: data['teamId'] ?? '',
      teamName: data['teamName'] ?? '',
      teamLogoUrl: data['teamLogoUrl'] ?? '',
      eventId: data['eventId'],
      channelName: data['channelName'] ?? '',
      hostUid: data['hostUid'],
      status: StreamStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => StreamStatus.scheduled,
      ),
      viewerCount: data['viewerCount'] ?? 0,
      scheduledAt: (data['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      endedAt: (data['endedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'teamId': teamId,
      'teamName': teamName,
      'teamLogoUrl': teamLogoUrl,
      'eventId': eventId,
      'channelName': channelName,
      'hostUid': hostUid,
      'status': status.name,
      'viewerCount': viewerCount,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'endedAt': endedAt != null ? Timestamp.fromDate(endedAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get isLive => status == StreamStatus.live;
  bool get hasEnded => status == StreamStatus.ended;
}

class ChatMessage {
  final String id;
  final String oddsId;
  final String userName;
  final String? userPhotoUrl;
  final String message;
  final DateTime sentAt;

  ChatMessage({
    required this.id,
    required this.oddsId,
    required this.userName,
    this.userPhotoUrl,
    required this.message,
    required this.sentAt,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      oddsId: data['oddsId'] ?? '',
      userName: data['userName'] ?? '',
      userPhotoUrl: data['userPhotoUrl'],
      message: data['message'] ?? '',
      sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'oddsId': oddsId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'message': message,
      'sentAt': Timestamp.fromDate(sentAt),
    };
  }
}
