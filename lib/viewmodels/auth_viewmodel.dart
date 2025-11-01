import 'package:flutter/foundation.dart';
import 'package:zyneventures/config/app_colors.dart';
import 'package:zyneventures/core/services/snackbar_service.dart';
import 'package:zyneventures/data/repositories/auth_repository.dart';

/// Enum to represent the state of the ViewModel.
/// [Idle]: No operation is running.
/// [Busy]: An asynchronous operation (like API call) is in progress.
enum ViewState { Idle, Busy }

/// AuthViewModel
///
/// Handles all authentication logic and state management for the UI (Views).
/// It communicates with the AuthRepository to perform Firebase operations.
class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;
  AuthViewModel({required AuthRepository authRepository})
    : _authRepository = authRepository;

  // --- STATE MANAGEMENT ---

  // Private state variable
  ViewState _state = ViewState.Idle;

  // Public getter for the state, so the UI can read it but not modify it directly.
  ViewState get state => _state;

  /// Sets the view state and notifies listeners (the UI) to rebuild.
  void _setState(ViewState viewState) {
    _state = viewState;
    notifyListeners();
  }

  bool _isEyeOpen = false;
  bool get isEyeOpen => _isEyeOpen;


  void togglePassword(){
    _isEyeOpen = !_isEyeOpen;
    notifyListeners();
  }

  // --- AUTHENTICATION METHODS ---

  /// Signs in a user with email and password.
  Future<void> signIn({required String email, required String password}) async {
    _setState(ViewState.Busy);
    try {
      await _authRepository.signIn(email: email, password: password);
      _setState(ViewState.Idle);
    } catch (e) {
      _setState(ViewState.Idle);
      print("Login error $e");
      SnackbarService.show(e.toString(), backgroundColor: AppColors.red);
    }
  }

  /// Creates a new user account with email and password.
  Future<bool> signUp({required String email, required String password}) async {
    _setState(ViewState.Busy);
    try {
      await _authRepository.signUp(email: email, password: password);
      _setState(ViewState.Idle);
      return true;
    } catch (e) {
      _setState(ViewState.Idle);
      rethrow;
    }
  }

  // Sends a password reset link to the user's email.
  Future<bool> sendPasswordResetEmail({required String email}) async {
    _setState(ViewState.Busy);
    try {
      await _authRepository.sendPasswordResetEmail(email: email);
      _setState(ViewState.Idle);
      SnackbarService.show('Sent password reset link',backgroundColor: AppColors.green);
      return true;
    } catch (e) {
      _setState(ViewState.Idle);
      rethrow;
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    _setState(ViewState.Busy);
    try {
      await _authRepository.signOut();
      _setState(ViewState.Idle);
    } catch (e) {
      SnackbarService.show(e.toString(), backgroundColor: AppColors.red);
      rethrow;
    } finally {
      _setState(ViewState.Idle);
    }
  }

}
