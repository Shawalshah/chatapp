import 'package:flutter/material.dart';
import '../data/models/bet_model.dart';
import '../data/models/event_model.dart';
import '../data/repositories/bet_repository.dart';
import '../data/repositories/event_repository.dart';

class BettingViewModel extends ChangeNotifier {
  final BetRepository _betRepository = BetRepository();
  final EventRepository _eventRepository = EventRepository();

  List<BetModel> _activeBets = [];
  List<BetModel> _betHistory = [];
  EventModel? _selectedEvent;
  bool _isLoading = false;
  bool _isPlacingBet = false;
  String? _error;
  int _selectedAmount = 100;

  List<BetModel> get activeBets => _activeBets;
  List<BetModel> get betHistory => _betHistory;
  EventModel? get selectedEvent => _selectedEvent;
  bool get isLoading => _isLoading;
  bool get isPlacingBet => _isPlacingBet;
  String? get error => _error;
  int get selectedAmount => _selectedAmount;

  void loadUserBets(String userId) {
    _betRepository.getActiveBets(userId).listen((bets) {
      _activeBets = bets;
      notifyListeners();
    });
  }

  Future<void> loadBetHistory(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _betHistory = await _betRepository.getBetHistory(userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> selectEvent(String eventId) async {
    _isLoading = true;
    notifyListeners();

    _selectedEvent = await _eventRepository.getEventById(eventId);
    _isLoading = false;
    notifyListeners();
  }

  void setSelectedAmount(int amount) {
    _selectedAmount = amount;
    notifyListeners();
  }

  int get potentialWinnings {
    if (_selectedEvent == null) return 0;
    return (_selectedAmount * _selectedEvent!.odds).round();
  }

  Future<BetModel?> placeBet({
    required String userId,
  }) async {
    if (_selectedEvent == null) {
      _error = 'No event selected';
      notifyListeners();
      return null;
    }

    _isPlacingBet = true;
    _error = null;
    notifyListeners();

    try {
      final bet = await _betRepository.placeBet(
        oddsId: userId,
        eventId: _selectedEvent!.id,
        eventTitle: _selectedEvent!.title,
        teamId: _selectedEvent!.teamId,
        teamName: _selectedEvent!.teamName,
        stakeAmount: _selectedAmount,
        rewardMultiplier: _selectedEvent!.odds,
      );

      _isPlacingBet = false;
      notifyListeners();
      return bet;
    } catch (e) {
      _error = e.toString();
      _isPlacingBet = false;
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedEvent() {
    _selectedEvent = null;
    _selectedAmount = 100;
    notifyListeners();
  }
}
