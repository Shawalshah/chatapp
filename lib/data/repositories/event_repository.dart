import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../../core/constants/app_constants.dart';

class EventRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _eventsRef =>
      _firestore.collection(AppConstants.eventsCollection);

  Stream<List<EventModel>> getUpcomingEvents() {
    return _eventsRef
        .where('status', isEqualTo: EventStatus.upcoming.name)
        .orderBy('startTime')
        .limit(20)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList());
  }

  Stream<List<EventModel>> getLiveEvents() {
    return _eventsRef
        .where('status', isEqualTo: EventStatus.live.name)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList());
  }

  Stream<List<EventModel>> getEventsByTeam(String teamId) {
    return _eventsRef
        .where('teamId', isEqualTo: teamId)
        .orderBy('startTime', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList());
  }

  Future<EventModel?> getEventById(String eventId) async {
    final doc = await _eventsRef.doc(eventId).get();
    if (doc.exists) {
      return EventModel.fromFirestore(doc);
    }
    return null;
  }

  Stream<EventModel?> watchEvent(String eventId) {
    return _eventsRef.doc(eventId).snapshots().map((doc) {
      if (doc.exists) {
        return EventModel.fromFirestore(doc);
      }
      return null;
    });
  }

  Future<List<EventModel>> getEventsByCategory(String category) async {
    final snapshot = await _eventsRef
        .where('category', isEqualTo: category)
        .where('status', whereIn: [EventStatus.upcoming.name, EventStatus.live.name])
        .orderBy('startTime')
        .limit(20)
        .get();

    return snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
  }

  Future<List<EventModel>> searchEvents(String query) async {
    final snapshot = await _eventsRef
        .where('status', whereIn: [EventStatus.upcoming.name, EventStatus.live.name])
        .orderBy('title')
        .startAt([query])
        .endAt(['$query\uf8ff'])
        .limit(20)
        .get();

    return snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
  }

  Stream<List<EventModel>> getTrendingEvents() {
    return _eventsRef
        .where('status', whereIn: [EventStatus.upcoming.name, EventStatus.live.name])
        .orderBy('totalBettors', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList());
  }
}
