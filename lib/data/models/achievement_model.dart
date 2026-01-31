import 'package:cloud_firestore/cloud_firestore.dart';

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String iconUrl;
  final String category;
  final int requiredValue;
  final int rewardCredits;
  final DateTime? unlockedAt;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconUrl,
    required this.category,
    required this.requiredValue,
    this.rewardCredits = 0,
    this.unlockedAt,
  });

  factory AchievementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AchievementModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      iconUrl: data['iconUrl'] ?? '',
      category: data['category'] ?? '',
      requiredValue: data['requiredValue'] ?? 0,
      rewardCredits: data['rewardCredits'] ?? 0,
      unlockedAt: (data['unlockedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'iconUrl': iconUrl,
      'category': category,
      'requiredValue': requiredValue,
      'rewardCredits': rewardCredits,
      'unlockedAt': unlockedAt != null ? Timestamp.fromDate(unlockedAt!) : null,
    };
  }

  bool get isUnlocked => unlockedAt != null;
}

class PredefinedAchievements {
  static List<AchievementModel> get all => [
    AchievementModel(
      id: 'first_bet',
      title: 'First Step',
      description: 'Place your first bet',
      iconUrl: '🎯',
      category: 'betting',
      requiredValue: 1,
      rewardCredits: 50,
    ),
    AchievementModel(
      id: 'ten_bets',
      title: 'Getting Started',
      description: 'Place 10 bets',
      iconUrl: '🔥',
      category: 'betting',
      requiredValue: 10,
      rewardCredits: 100,
    ),
    AchievementModel(
      id: 'first_win',
      title: 'Winner Winner',
      description: 'Win your first bet',
      iconUrl: '🏆',
      category: 'winning',
      requiredValue: 1,
      rewardCredits: 100,
    ),
    AchievementModel(
      id: 'five_wins',
      title: 'On a Roll',
      description: 'Win 5 bets',
      iconUrl: '⭐',
      category: 'winning',
      requiredValue: 5,
      rewardCredits: 250,
    ),
    AchievementModel(
      id: 'follow_team',
      title: 'Team Player',
      description: 'Follow your first team',
      iconUrl: '👥',
      category: 'social',
      requiredValue: 1,
      rewardCredits: 25,
    ),
    AchievementModel(
      id: 'five_teams',
      title: 'Super Fan',
      description: 'Follow 5 teams',
      iconUrl: '🌟',
      category: 'social',
      requiredValue: 5,
      rewardCredits: 100,
    ),
    AchievementModel(
      id: 'watch_stream',
      title: 'Spectator',
      description: 'Watch your first live stream',
      iconUrl: '📺',
      category: 'streaming',
      requiredValue: 1,
      rewardCredits: 50,
    ),
    AchievementModel(
      id: 'big_winner',
      title: 'Big Winner',
      description: 'Win 1000 credits in a single bet',
      iconUrl: '💰',
      category: 'winning',
      requiredValue: 1000,
      rewardCredits: 500,
    ),
  ];
}
