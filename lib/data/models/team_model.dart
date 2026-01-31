import 'package:cloud_firestore/cloud_firestore.dart';

class TeamModel {
  final String id;
  final String name;
  final String description;
  final String logoUrl;
  final String coverUrl;
  final String industry;
  final int followers;
  final int totalChallenges;
  final int challengesWon;
  final double successRate;
  final int ranking;
  final List<String> athleteIds;
  final bool isLive;
  final String? currentStreamId;
  final DateTime createdAt;

  TeamModel({
    required this.id,
    required this.name,
    required this.description,
    required this.logoUrl,
    this.coverUrl = '',
    required this.industry,
    this.followers = 0,
    this.totalChallenges = 0,
    this.challengesWon = 0,
    this.successRate = 0.0,
    this.ranking = 0,
    this.athleteIds = const [],
    this.isLive = false,
    this.currentStreamId,
    required this.createdAt,
  });

  factory TeamModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TeamModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      logoUrl: data['logoUrl'] ?? '',
      coverUrl: data['coverUrl'] ?? '',
      industry: data['industry'] ?? '',
      followers: data['followers'] ?? 0,
      totalChallenges: data['totalChallenges'] ?? 0,
      challengesWon: data['challengesWon'] ?? 0,
      successRate: (data['successRate'] ?? 0.0).toDouble(),
      ranking: data['ranking'] ?? 0,
      athleteIds: List<String>.from(data['athleteIds'] ?? []),
      isLive: data['isLive'] ?? false,
      currentStreamId: data['currentStreamId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'logoUrl': logoUrl,
      'coverUrl': coverUrl,
      'industry': industry,
      'followers': followers,
      'totalChallenges': totalChallenges,
      'challengesWon': challengesWon,
      'successRate': successRate,
      'ranking': ranking,
      'athleteIds': athleteIds,
      'isLive': isLive,
      'currentStreamId': currentStreamId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  TeamModel copyWith({
    String? id,
    String? name,
    String? description,
    String? logoUrl,
    String? coverUrl,
    String? industry,
    int? followers,
    int? totalChallenges,
    int? challengesWon,
    double? successRate,
    int? ranking,
    List<String>? athleteIds,
    bool? isLive,
    String? currentStreamId,
    DateTime? createdAt,
  }) {
    return TeamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      industry: industry ?? this.industry,
      followers: followers ?? this.followers,
      totalChallenges: totalChallenges ?? this.totalChallenges,
      challengesWon: challengesWon ?? this.challengesWon,
      successRate: successRate ?? this.successRate,
      ranking: ranking ?? this.ranking,
      athleteIds: athleteIds ?? this.athleteIds,
      isLive: isLive ?? this.isLive,
      currentStreamId: currentStreamId ?? this.currentStreamId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
