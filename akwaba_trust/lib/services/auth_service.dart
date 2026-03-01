import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_models.dart';
import '../services/api_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    await ApiService().loadToken();
    await _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      _setLoading(true);
      final response = await ApiService().getCurrentUser();
      if (response.statusCode == 200) {
        _currentUser = User.fromJson(response.data);
        notifyListeners();
      }
    } catch (e) {
      // L'utilisateur n'est pas connecté
      _clearError();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshCurrentUser() async {
    await _loadCurrentUser();
  }

  Future<bool> login(String email, String password) async {
    try {
      _setLoading(true);
      _clearError();
      
      final response = await ApiService().login(email, password);
      
      if (response.statusCode == 200) {
        _currentUser = User.fromJson(response.data['user']);
        notifyListeners();
        return true;
      } else {
        _setError('Login failed');
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(
    String email,
    String password,
    String fullName,
    String username, {
    String role = 'tourist',
    String? phone,
  }) async {
    try {
      _setLoading(true);
      _clearError();
      
      final response = await ApiService().register(
        email,
        password,
        fullName,
        username,
        role: role,
        phone: phone,
      );
      
      if (response.statusCode == 201) {
        _currentUser = User.fromJson(response.data['user']);
        notifyListeners();
        return true;
      } else {
        _setError('Registration failed');
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      await ApiService().logout();
    } catch (e) {
      // Ignorer l'erreur de logout
    } finally {
      _currentUser = null;
      notifyListeners();
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
