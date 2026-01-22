import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_models.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  String? _token;
  User? _user;
  bool _isLoading = false;

  String? get token => _token;
  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;

  Future<void> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final tokenData = await _apiService.login(username, password);
      _token = tokenData.accessToken;
      await _saveToken(_token!);
      await fetchProfile();
    } catch (e) {
      // Clean up token if login fails but partial state (unlikely here but good practice)
      _token = null;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(UserCreate userCreate) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.register(userCreate);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProfile() async {
    if (_token == null) return;
    try {
      _user = await _apiService.getProfile(_token!);
      notifyListeners();
    } catch (e) {
      print('Failed to fetch profile: $e');
      // If profile fetch fails (e.g. 401), maybe logout?
      // logout();
    }
  }
  
  Future<void> updateProfile(UserBase userBase) async {
      if (_token == null) return;
       _isLoading = true;
      notifyListeners();
      try {
        _user = await _apiService.updateProfile(_token!, userBase);
      } catch (e) {
        rethrow;
      } finally {
        _isLoading = false;
        notifyListeners();
      }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) {
      return false;
    }
    _token = prefs.getString('token');
    notifyListeners();
    
    // Validate token by fetching profile
    try {
      await fetchProfile();
      return true;
    } catch (e) {
      logout();
      return false;
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }
}
