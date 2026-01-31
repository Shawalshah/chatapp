import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bet_model.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class BetRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _userBetsRef(String oddsId) => _firestore
      .collection(AppConstants.usersCollection)
      .doc(oddsId)
      .collection(AppConstants.betsCollection);

  Future<BetModel?> placeBet({
    required String oddsId,
    required String eventId,
    required String eventTitle,
    required String teamId,
    required String teamName,
    required int stakeAmount,
    required double rewardMultiplier,
  }) async {
    try {
      final betRef = _firestore.collection(AppConstants.betsCollection).doc();

      final bet = BetModel(
        id: betRef.id,
        oddsId: oddsId,
        eventId: eventId,
        eventTitle: eventTitle,
        teamId: teamId,
        teamName: teamName,
        stakeAmount: stakeAmount,
        rewardMultiplier: rewardMultiplier,
        rewardAmount: 0,
        status: BetStatus.placed,
        createdAt: DateTime.now(),
      );

      await _firestore.runTransaction((transaction) async {
        // NO wallet deduction - just record the stake
        final userRef = _firestore.collection(AppConstants.usersCollection).doc(oddsId);
        transaction.update(userRef, {
          'totalBets': FieldValue.increment(1),
        });

        // Create bet document
        transaction.set(betRef, bet.toFirestore());

        // Update event stats (for analytics only)
        final eventRef = _firestore.collection(AppConstants.eventsCollection).doc(eventId);
        transaction.update(eventRef, {
          'totalPool': FieldValue.increment(stakeAmount),
          'totalBettors': FieldValue.increment(1),
        });
      });

      return bet;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<BetModel>> getUserBets(String oddsId) {
    return _userBetsRef(oddsId)
        .orderBy('placedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BetModel.fromFirestore(doc)).toList());
  }

  Stream<List<BetModel>> getActiveBets(String oddsId) {
    return _firestore
        .collection(AppConstants.betsCollection)
        .where('uid', isEqualTo: oddsId)
        .where('status', isEqualTo: BetStatus.placed.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BetModel.fromFirestore(doc)).toList());
  }

  Future<List<BetModel>> getBetHistory(String oddsId) async {
    final snapshot = await _firestore
        .collection(AppConstants.betsCollection)
        .where('uid', isEqualTo: oddsId)
        .where('status', whereIn: [BetStatus.won.name, BetStatus.lost.name])
        .orderBy('settledAt', descending: true)
        .limit(50)
        .get();

    return snapshot.docs.map((doc) => BetModel.fromFirestore(doc)).toList();
  }

  Future<void> settleBetAsWon({
    required String oddsId,
    required String betId,
    required int rewardAmount,
  }) async {
    final batch = _firestore.batch();

    final betRef = _firestore.collection(AppConstants.betsCollection).doc(betId);
    batch.update(betRef, {
      'status': BetStatus.won.name,
      'settledAt': Timestamp.now(),
      'rewardAmount': rewardAmount,
    });

    // Only ADD credits on win - no-loss mechanic
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(oddsId),
      {
        'credits': FieldValue.increment(rewardAmount),
        'totalWinnings': FieldValue.increment(rewardAmount),
        'wins': FieldValue.increment(1),
      },
    );

    await batch.commit();
  }

  Future<void> settleBetAsLost({
    required String betId,
  }) async {
    // Just mark as lost - NO wallet change (no-loss mechanic)
    await _firestore.collection(AppConstants.betsCollection).doc(betId).update({
      'status': BetStatus.lost.name,
      'settledAt': Timestamp.now(),
    });
  }

  Future<Map<String, dynamic>> getUserBetStats(String oddsId) async {
    final userDoc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(oddsId)
        .get();

    if (userDoc.exists) {
      final user = UserModel.fromFirestore(userDoc);
      return {
        'totalBets': user.totalBets,
        'wins': user.wins,
        'totalWinnings': user.totalWinnings,
        'winRate': user.winRate,
      };
    }
    return {
      'totalBets': 0,
      'wins': 0,
      'totalWinnings': 0,
      'winRate': 0.0,
    };
  }
}
