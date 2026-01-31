import 'package:cloud_firestore/cloud_firestore.dart';

enum EventStatus { upcoming, open, live, completed, cancelled }

class EventModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String teamId;
  final String teamName;
  final String teamLogoUrl;
  final DateTime startTime;
  final DateTime endTime;
  final EventStatus status;
  final double targetAmount;
  final double currentAmount;
  final double odds;
  final int totalBets;
  final int totalBettors;
  final int prizePool;
  final int totalPool;
  final bool isLive;
  final String? streamId;
  final String category;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.teamId,
    required this.teamName,
    this.teamLogoUrl = '',
    required this.startTime,
    required this.endTime,
    this.status = EventStatus.upcoming,
    required this.targetAmount,
    this.currentAmount = 0,
    this.odds = 1.5,
    this.totalBets = 0,
    this.totalBettors = 0,
    this.prizePool = 0,
    this.totalPool = 0,
    this.isLive = false,
    this.streamId,
    required this.category,
    required this.createdAt,
  });

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      teamId: data['teamId'] ?? '',
      teamName: data['teamName'] ?? '',
      teamLogoUrl: data['teamLogoUrl'] ?? '',
      startTime: (data['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (data['endTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: EventStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => EventStatus.upcoming,
      ),
      targetAmount: (data['targetAmount'] ?? 0).toDouble(),
      currentAmount: (data['currentAmount'] ?? 0).toDouble(),
      odds: (data['odds'] ?? 1.5).toDouble(),
      totalBets: data['totalBets'] ?? 0,
      totalBettors: data['totalBettors'] ?? 0,
      prizePool: data['prizePool'] ?? 0,
      totalPool: data['totalPool'] ?? 0,
      isLive: data['isLive'] ?? false,
      streamId: data['streamId'],
      category: data['category'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'teamId': teamId,
      'teamName': teamName,
      'teamLogoUrl': teamLogoUrl,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'status': status.name,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'odds': odds,
      'totalBets': totalBets,
      'totalBettors': totalBettors,
      'prizePool': prizePool,
      'totalPool': totalPool,
      'isLive': isLive,
      'streamId': streamId,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  double get progress => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
  
  bool get isCompleted => status == EventStatus.completed;
  bool get isSuccess => isCompleted && currentAmount >= targetAmount;
  
  Duration get timeRemaining => endTime.difference(DateTime.now());
  bool get hasEnded => DateTime.now().isAfter(endTime);
}
