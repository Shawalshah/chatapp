import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/team_model.dart';
import '../../core/constants/app_constants.dart';

class TeamRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _teamsRef =>
      _firestore.collection(AppConstants.teamsCollection);

  Stream<List<TeamModel>> getAllTeams() {
    return _teamsRef
        .orderBy('ranking')
        .limit(50)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TeamModel.fromFirestore(doc)).toList());
  }

  Stream<List<TeamModel>> getTrendingTeams() {
    return _teamsRef
        .orderBy('followers', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TeamModel.fromFirestore(doc)).toList());
  }

  Stream<List<TeamModel>> getLiveTeams() {
    return _teamsRef
        .where('isLive', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TeamModel.fromFirestore(doc)).toList());
  }

  Future<TeamModel?> getTeamById(String teamId) async {
    final doc = await _teamsRef.doc(teamId).get();
    if (doc.exists) {
      return TeamModel.fromFirestore(doc);
    }
    return null;
  }

  Stream<TeamModel?> watchTeam(String teamId) {
    return _teamsRef.doc(teamId).snapshots().map((doc) {
      if (doc.exists) {
        return TeamModel.fromFirestore(doc);
      }
      return null;
    });
  }

  Future<List<TeamModel>> getTeamsByIds(List<String> teamIds) async {
    if (teamIds.isEmpty) return [];
    
    final snapshot = await _teamsRef
        .where(FieldPath.documentId, whereIn: teamIds.take(10).toList())
        .get();

    return snapshot.docs.map((doc) => TeamModel.fromFirestore(doc)).toList();
  }

  Future<List<TeamModel>> searchTeams(String query) async {
    final snapshot = await _teamsRef
        .orderBy('name')
        .startAt([query])
        .endAt(['$query\uf8ff'])
        .limit(20)
        .get();

    return snapshot.docs.map((doc) => TeamModel.fromFirestore(doc)).toList();
  }

  Future<List<TeamModel>> getTeamsByIndustry(String industry) async {
    final snapshot = await _teamsRef
        .where('industry', isEqualTo: industry)
        .orderBy('ranking')
        .limit(20)
        .get();

    return snapshot.docs.map((doc) => TeamModel.fromFirestore(doc)).toList();
  }

  Future<void> followTeam(String teamId, String oddsId) async {
    final batch = _firestore.batch();
    
    batch.update(_teamsRef.doc(teamId), {
      'followers': FieldValue.increment(1),
    });
    
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(oddsId),
      {
        'followedTeams': FieldValue.arrayUnion([teamId]),
      },
    );
    
    await batch.commit();
  }

  Future<void> unfollowTeam(String teamId, String oddsId) async {
    final batch = _firestore.batch();
    
    batch.update(_teamsRef.doc(teamId), {
      'followers': FieldValue.increment(-1),
    });
    
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(oddsId),
      {
        'followedTeams': FieldValue.arrayRemove([teamId]),
      },
    );
    
    await batch.commit();
  }

  Stream<List<TeamModel>> getLeaderboard() {
    return _teamsRef
        .orderBy('successRate', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TeamModel.fromFirestore(doc)).toList());
  }
}
