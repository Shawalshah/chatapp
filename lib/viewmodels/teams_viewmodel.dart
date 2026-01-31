import 'package:flutter/material.dart';
import '../data/models/team_model.dart';
import '../data/repositories/team_repository.dart';

class TeamsViewModel extends ChangeNotifier {
  final TeamRepository _teamRepository = TeamRepository();

  List<TeamModel> _allTeams = [];
  List<TeamModel> _leaderboard = [];
  List<TeamModel> _followedTeams = [];
  TeamModel? _selectedTeam;
  bool _isLoading = true;
  String? _error;

  List<TeamModel> get allTeams => _allTeams;
  List<TeamModel> get leaderboard => _leaderboard;
  List<TeamModel> get followedTeams => _followedTeams;
  TeamModel? get selectedTeam => _selectedTeam;
  bool get isLoading => _isLoading;
  String? get error => _error;

  TeamsViewModel() {
    _init();
  }

  void _init() {
    _teamRepository.getAllTeams().listen((teams) {
      _allTeams = teams;
      _isLoading = false;
      notifyListeners();
    });

    _teamRepository.getLeaderboard().listen((teams) {
      _leaderboard = teams;
      notifyListeners();
    });
  }

  Future<void> loadFollowedTeams(List<String> teamIds) async {
    if (teamIds.isEmpty) {
      _followedTeams = [];
      notifyListeners();
      return;
    }

    try {
      _followedTeams = await _teamRepository.getTeamsByIds(teamIds);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> selectTeam(String teamId) async {
    _isLoading = true;
    notifyListeners();

    _selectedTeam = await _teamRepository.getTeamById(teamId);
    _isLoading = false;
    notifyListeners();
  }

  void watchTeam(String teamId) {
    _teamRepository.watchTeam(teamId).listen((team) {
      _selectedTeam = team;
      notifyListeners();
    });
  }

  Future<void> followTeam(String teamId, String userId) async {
    try {
      await _teamRepository.followTeam(teamId, userId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> unfollowTeam(String teamId, String userId) async {
    try {
      await _teamRepository.unfollowTeam(teamId, userId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<List<TeamModel>> searchTeams(String query) async {
    return await _teamRepository.searchTeams(query);
  }

  void clearSelectedTeam() {
    _selectedTeam = null;
    notifyListeners();
  }
}
