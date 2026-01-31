import 'package:cloud_firestore/cloud_firestore.dart';

enum LiveStatus { scheduled, live, ended }

class LiveStreamModel {
  final String id;
  final String oddsId;
  final String hostName;
  final String? hostPhotoUrl;
  final String channelName;
  final String? title;
  final String? description;
  final LiveStatus status;
  final int viewerCount;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final DateTime createdAt;
  final String? thumbnailUrl;
  final List<String> tags;

  LiveStreamModel({
    required this.id,
    required this.oddsId,
    required this.hostName,
    this.hostPhotoUrl,
    required this.channelName,
    this.title,
    this.description,
    this.status = LiveStatus.live,
    this.viewerCount = 0,
    this.startedAt,
    this.endedAt,
    required this.createdAt,
    this.thumbnailUrl,
    this.tags = const [],
  });

  factory LiveStreamModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LiveStreamModel(
      id: doc.id,
      oddsId: data['uid'] ?? data['hostId'] ?? '',
      hostName: data['hostName'] ?? 'Anonymous',
      hostPhotoUrl: data['hostPhotoUrl'],
      channelName: data['channelName'] ?? doc.id,
      title: data['title'],
      description: data['description'],
      status: LiveStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => LiveStatus.live,
      ),
      viewerCount: data['viewerCount'] ?? 0,
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      endedAt: (data['endedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      thumbnailUrl: data['thumbnailUrl'],
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': oddsId,
      'hostName': hostName,
      'hostPhotoUrl': hostPhotoUrl,
      'channelName': channelName,
      'title': title,
      'description': description,
      'status': status.name,
      'viewerCount': viewerCount,
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'endedAt': endedAt != null ? Timestamp.fromDate(endedAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'thumbnailUrl': thumbnailUrl,
      'tags': tags,
    };
  }

  LiveStreamModel copyWith({
    String? id,
    String? oddsId,
    String? hostName,
    String? hostPhotoUrl,
    String? channelName,
    String? title,
    String? description,
    LiveStatus? status,
    int? viewerCount,
    DateTime? startedAt,
    DateTime? endedAt,
    DateTime? createdAt,
    String? thumbnailUrl,
    List<String>? tags,
  }) {
    return LiveStreamModel(
      id: id ?? this.id,
      oddsId: oddsId ?? this.oddsId,
      hostName: hostName ?? this.hostName,
      hostPhotoUrl: hostPhotoUrl ?? this.hostPhotoUrl,
      channelName: channelName ?? this.channelName,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      viewerCount: viewerCount ?? this.viewerCount,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      createdAt: createdAt ?? this.createdAt,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      tags: tags ?? this.tags,
    );
  }
}

class LiveComment {
  final String id;
  final String oddsId;
  final String userName;
  final String? userPhotoUrl;
  final String message;
  final DateTime createdAt;
  final String type;

  LiveComment({
    required this.id,
    required this.oddsId,
    required this.userName,
    this.userPhotoUrl,
    required this.message,
    required this.createdAt,
    this.type = 'text',
  });

  factory LiveComment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LiveComment(
      id: doc.id,
      oddsId: data['uid'] ?? '',
      userName: data['userName'] ?? 'Anonymous',
      userPhotoUrl: data['userPhotoUrl'],
      message: data['message'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      type: data['type'] ?? 'text',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': oddsId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
      'type': type,
    };
  }
}
