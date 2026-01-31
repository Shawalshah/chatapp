import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final int credits;
  final int totalWinnings;
  final int totalBets;
  final int wins;
  final List<String> followedTeams;
  final List<String> followedAthletes;
  final List<String> achievements;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isOnboardingComplete;
  final String? fcmToken;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.credits = 1000,
    this.totalWinnings = 0,
    this.totalBets = 0,
    this.wins = 0,
    this.followedTeams = const [],
    this.followedAthletes = const [],
    this.achievements = const [],
    required this.createdAt,
    this.lastLoginAt,
    this.isOnboardingComplete = false,
    this.fcmToken,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoUrl: data['photoUrl'],
      credits: data['credits'] ?? 1000,
      totalWinnings: data['totalWinnings'] ?? 0,
      totalBets: data['totalBets'] ?? 0,
      wins: data['wins'] ?? 0,
      followedTeams: List<String>.from(data['followedTeams'] ?? []),
      followedAthletes: List<String>.from(data['followedAthletes'] ?? []),
      achievements: List<String>.from(data['achievements'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
      isOnboardingComplete: data['isOnboardingComplete'] ?? false,
      fcmToken: data['fcmToken'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'credits': credits,
      'totalWinnings': totalWinnings,
      'totalBets': totalBets,
      'wins': wins,
      'followedTeams': followedTeams,
      'followedAthletes': followedAthletes,
      'achievements': achievements,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
      'isOnboardingComplete': isOnboardingComplete,
      'fcmToken': fcmToken,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    int? credits,
    int? totalWinnings,
    int? totalBets,
    int? wins,
    List<String>? followedTeams,
    List<String>? followedAthletes,
    List<String>? achievements,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isOnboardingComplete,
    String? fcmToken,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      credits: credits ?? this.credits,
      totalWinnings: totalWinnings ?? this.totalWinnings,
      totalBets: totalBets ?? this.totalBets,
      wins: wins ?? this.wins,
      followedTeams: followedTeams ?? this.followedTeams,
      followedAthletes: followedAthletes ?? this.followedAthletes,
      achievements: achievements ?? this.achievements,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  double get winRate => totalBets > 0 ? (wins / totalBets) * 100 : 0;
}
