import 'package:flutter/material.dart';
import 'package:mini_taskhub/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoggedIn = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> initialize() async {
    final user = AuthService.currentUser;
    _isLoggedIn = user != null;
    // Don't call notifyListeners() in initialize
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    // Delay notifyListeners to avoid build conflicts
    Future.microtask(() => notifyListeners());

    try {
      await AuthService.signIn(email, password);
      _isLoggedIn = true;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoggedIn = false;
    } finally {
      _isLoading = false;
      // Delay notifyListeners to avoid build conflicts
      Future.microtask(() => notifyListeners());
    }
  }

  Future<void> signUp(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    // Delay notifyListeners to avoid build conflicts
    Future.microtask(() => notifyListeners());

    try {
      await AuthService.signUp(email, password);
      _isLoggedIn = true;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoggedIn = false;
    } finally {
      _isLoading = false;
      // Delay notifyListeners to avoid build conflicts
      Future.microtask(() => notifyListeners());
    }
  }

  Future<void> signOut() async {
    try {
      await AuthService.signOut();
      _isLoggedIn = false;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      // Delay notifyListeners to avoid build conflicts
      Future.microtask(() => notifyListeners());
    }
  }

  void clearError() {
    _errorMessage = null;
    // Delay notifyListeners to avoid build conflicts
    Future.microtask(() => notifyListeners());
  }
}
