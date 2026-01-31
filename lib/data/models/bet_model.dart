import 'package:cloud_firestore/cloud_firestore.dart';

enum BetStatus { placed, won, lost }

class BetModel {
  final String id;
  final String oddsId;
  final String eventId;
  final String eventTitle;
  final String teamId;
  final String teamName;
  final int stakeAmount;
  final double rewardMultiplier;
  final int rewardAmount;
  final BetStatus status;
  final DateTime createdAt;
  final DateTime? settledAt;

  BetModel({
    required this.id,
    required this.oddsId,
    required this.eventId,
    required this.eventTitle,
    required this.teamId,
    required this.teamName,
    required this.stakeAmount,
    required this.rewardMultiplier,
    this.rewardAmount = 0,
    this.status = BetStatus.placed,
    required this.createdAt,
    this.settledAt,
  });

  int get estimatedReward => (stakeAmount * rewardMultiplier).round();

  factory BetModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BetModel(
      id: doc.id,
      oddsId: data['uid'] ?? data['oddsId'] ?? '',
      eventId: data['eventId'] ?? '',
      eventTitle: data['eventTitle'] ?? '',
      teamId: data['teamId'] ?? '',
      teamName: data['teamName'] ?? '',
      stakeAmount: data['stakeAmount'] ?? data['amount'] ?? 0,
      rewardMultiplier: (data['rewardMultiplier'] ?? data['odds'] ?? 1.0).toDouble(),
      rewardAmount: data['rewardAmount'] ?? data['winnings'] ?? 0,
      status: BetStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => BetStatus.placed,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      settledAt: (data['settledAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': oddsId,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'teamId': teamId,
      'teamName': teamName,
      'stakeAmount': stakeAmount,
      'rewardMultiplier': rewardMultiplier,
      'rewardAmount': rewardAmount,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'settledAt': settledAt != null ? Timestamp.fromDate(settledAt!) : null,
    };
  }

  BetModel copyWith({
    String? id,
    String? oddsId,
    String? eventId,
    String? eventTitle,
    String? teamId,
    String? teamName,
    int? stakeAmount,
    double? rewardMultiplier,
    int? rewardAmount,
    BetStatus? status,
    DateTime? createdAt,
    DateTime? settledAt,
  }) {
    return BetModel(
      id: id ?? this.id,
      oddsId: oddsId ?? this.oddsId,
      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,
      teamId: teamId ?? this.teamId,
      teamName: teamName ?? this.teamName,
      stakeAmount: stakeAmount ?? this.stakeAmount,
      rewardMultiplier: rewardMultiplier ?? this.rewardMultiplier,
      rewardAmount: rewardAmount ?? this.rewardAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      settledAt: settledAt ?? this.settledAt,
    );
  }
}
