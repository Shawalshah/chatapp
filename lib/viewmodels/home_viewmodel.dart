import 'package:flutter/material.dart';
import '../data/models/event_model.dart';
import '../data/models/team_model.dart';
import '../data/repositories/event_repository.dart';
import '../data/repositories/team_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final EventRepository _eventRepository = EventRepository();
  final TeamRepository _teamRepository = TeamRepository();

  List<EventModel> _liveEvents = [];
  List<EventModel> _upcomingEvents = [];
  List<TeamModel> _trendingTeams = [];
  bool _isLoading = true;
  String? _error;

  List<EventModel> get liveEvents => _liveEvents;
  List<EventModel> get upcomingEvents => _upcomingEvents;
  List<TeamModel> get trendingTeams => _trendingTeams;
  bool get isLoading => _isLoading;
  String? get error => _error;

  HomeViewModel() {
    _init();
  }

  void _init() {
    _eventRepository.getLiveEvents().listen((events) {
      _liveEvents = events;
      _isLoading = false;
      notifyListeners();
    });

    _eventRepository.getUpcomingEvents().listen((events) {
      _upcomingEvents = events;
      notifyListeners();
    });

    _teamRepository.getTrendingTeams().listen((teams) {
      _trendingTeams = teams;
      notifyListeners();
    });
  }

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoading = false;
    notifyListeners();
  }
}
