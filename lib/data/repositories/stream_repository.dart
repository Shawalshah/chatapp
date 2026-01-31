import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/stream_model.dart';
import '../../core/constants/app_constants.dart';

class StreamRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _streamsRef =>
      _firestore.collection(AppConstants.streamsCollection);

  Stream<List<StreamModel>> getLiveStreams() {
    return _streamsRef
        .where('status', isEqualTo: StreamStatus.live.name)
        .orderBy('viewerCount', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => StreamModel.fromFirestore(doc)).toList());
  }

  Stream<List<StreamModel>> getUpcomingStreams() {
    return _streamsRef
        .where('status', isEqualTo: StreamStatus.scheduled.name)
        .orderBy('scheduledAt')
        .limit(20)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => StreamModel.fromFirestore(doc)).toList());
  }

  Future<StreamModel?> getStreamById(String streamId) async {
    final doc = await _streamsRef.doc(streamId).get();
    if (doc.exists) {
      return StreamModel.fromFirestore(doc);
    }
    return null;
  }

  Stream<StreamModel?> watchStream(String streamId) {
    return _streamsRef.doc(streamId).snapshots().map((doc) {
      if (doc.exists) {
        return StreamModel.fromFirestore(doc);
      }
      return null;
    });
  }

  Stream<List<StreamModel>> getStreamsByTeam(String teamId) {
    return _streamsRef
        .where('teamId', isEqualTo: teamId)
        .orderBy('scheduledAt', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => StreamModel.fromFirestore(doc)).toList());
  }

  Future<void> incrementViewerCount(String streamId) async {
    await _streamsRef.doc(streamId).update({
      'viewerCount': FieldValue.increment(1),
    });
  }

  Future<void> decrementViewerCount(String streamId) async {
    await _streamsRef.doc(streamId).update({
      'viewerCount': FieldValue.increment(-1),
    });
  }

  Stream<List<ChatMessage>> getStreamChat(String streamId) {
    return _streamsRef
        .doc(streamId)
        .collection(AppConstants.chatCollection)
        .orderBy('sentAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ChatMessage.fromFirestore(doc)).toList());
  }

  Future<void> sendChatMessage({
    required String streamId,
    required String oddsId,
    required String userName,
    String? userPhotoUrl,
    required String message,
  }) async {
    await _streamsRef
        .doc(streamId)
        .collection(AppConstants.chatCollection)
        .add(ChatMessage(
          id: '',
          oddsId: oddsId,
          userName: userName,
          userPhotoUrl: userPhotoUrl,
          message: message,
          sentAt: DateTime.now(),
        ).toFirestore());
  }
}
