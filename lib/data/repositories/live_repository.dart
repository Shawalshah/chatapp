import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/live_stream_model.dart';
import '../../core/constants/app_constants.dart';

class LiveRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  CollectionReference get _liveStreamsRef => 
      _firestore.collection('live_streams');

  // Create a new live stream
  Future<LiveStreamModel> createLiveStream({
    required String oddsId,
    required String hostName,
    String? hostPhotoUrl,
    String? title,
    String? description,
  }) async {
    final channelName = 'live_${_uuid.v4().substring(0, 8)}';
    final docRef = _liveStreamsRef.doc();

    final stream = LiveStreamModel(
      id: docRef.id,
      oddsId: oddsId,
      hostName: hostName,
      hostPhotoUrl: hostPhotoUrl,
      channelName: channelName,
      title: title ?? '$hostName is live!',
      description: description,
      status: LiveStatus.live,
      viewerCount: 0,
      startedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );

    await docRef.set(stream.toFirestore());
    return stream;
  }

  // End a live stream
  Future<void> endLiveStream(String streamId) async {
    await _liveStreamsRef.doc(streamId).update({
      'status': LiveStatus.ended.name,
      'endedAt': Timestamp.now(),
    });
  }

  // Get all live streams
  Stream<List<LiveStreamModel>> getLiveStreams() {
    return _liveStreamsRef
        .where('status', isEqualTo: LiveStatus.live.name)
        .orderBy('startedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LiveStreamModel.fromFirestore(doc))
            .toList());
  }

  // Get a specific live stream
  Stream<LiveStreamModel?> watchLiveStream(String streamId) {
    return _liveStreamsRef.doc(streamId).snapshots().map((doc) {
      if (doc.exists) {
        return LiveStreamModel.fromFirestore(doc);
      }
      return null;
    });
  }

  // Increment viewer count
  Future<void> incrementViewerCount(String streamId) async {
    await _liveStreamsRef.doc(streamId).update({
      'viewerCount': FieldValue.increment(1),
    });
  }

  // Decrement viewer count
  Future<void> decrementViewerCount(String streamId) async {
    await _liveStreamsRef.doc(streamId).update({
      'viewerCount': FieldValue.increment(-1),
    });
  }

  // Send a comment to live stream
  Future<void> sendComment({
    required String streamId,
    required String oddsId,
    required String userName,
    String? userPhotoUrl,
    required String message,
    String type = 'text',
  }) async {
    await _liveStreamsRef.doc(streamId).collection('comments').add({
      'uid': oddsId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'message': message,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get live stream comments
  Stream<List<LiveComment>> getComments(String streamId) {
    return _liveStreamsRef
        .doc(streamId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LiveComment.fromFirestore(doc))
            .toList());
  }

  // Get user's live stream if active
  Future<LiveStreamModel?> getUserActiveLiveStream(String oddsId) async {
    final snapshot = await _liveStreamsRef
        .where('uid', isEqualTo: oddsId)
        .where('status', isEqualTo: LiveStatus.live.name)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return LiveStreamModel.fromFirestore(snapshot.docs.first);
    }
    return null;
  }
}
