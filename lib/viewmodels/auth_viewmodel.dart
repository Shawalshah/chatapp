import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../services/notification_service.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  AuthState _state = AuthState.initial;
  UserModel? _user;
  String? _errorMessage;

  AuthState get state => _state;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;

  AuthViewModel() {
    _init();
  }

  void _init() {
    _authRepository.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        try {
          _user = await _authRepository.getUserById(firebaseUser.uid);
          
          // If user document doesn't exist in Firestore, create it
          if (_user == null) {
            _user = await _authRepository.createUserDocument(firebaseUser);
          }
          
          _state = AuthState.authenticated;
          
          // Save FCM token on successful authentication
          await saveFcmTokenOnLogin();
        } catch (e) {
          // Still authenticated even if Firestore fails
          _user = UserModel(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            displayName: firebaseUser.displayName ?? firebaseUser.email?.split('@')[0] ?? 'User',
            createdAt: DateTime.now(),
          );
          _state = AuthState.authenticated;
        }
      } else {
        _user = null;
        _state = AuthState.unauthenticated;
      }
      notifyListeners();
    });
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      _state = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      _user = await _authRepository.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );

      if (_user != null) {
        _state = AuthState.authenticated;
        notifyListeners();
        return true;
      } else {
        _state = AuthState.error;
        _errorMessage = 'Failed to create account';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _state = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      _user = await _authRepository.signInWithEmail(
        email: email,
        password: password,
      );

      if (_user != null) {
        _state = AuthState.authenticated;
        notifyListeners();
        return true;
      } else {
        _state = AuthState.error;
        _errorMessage = 'Failed to sign in';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    _user = null;
    _state = AuthState.unauthenticated;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (_user != null) {
      await _authRepository.completeOnboarding(_user!.id);
      _user = _user!.copyWith(isOnboardingComplete: true);
      notifyListeners();
    }
  }

  Future<void> refreshUser() async {
    if (_authRepository.currentUser != null) {
      _user = await _authRepository.getUserById(_authRepository.currentUser!.uid);
      notifyListeners();
    }
  }

  Future<void> updateFcmToken(String token) async {
    if (_user != null) {
      await _authRepository.updateFcmToken(_user!.id, token);
      _user = _user!.copyWith(fcmToken: token);
      notifyListeners();
    }
  }

  Future<void> saveFcmTokenOnLogin() async {
    if (_user != null) {
      final notificationService = NotificationService();
      final token = await notificationService.getToken();
      if (token != null) {
        await updateFcmToken(token);
      }
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
