import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _userEmail = '';
  String _userName = '';
  bool _isAdmin = false;
  bool _isApiConnected = false;
  bool _isLoading = true;

  bool get isLoggedIn => _isLoggedIn;
  String get userEmail => _userEmail;
  String get userName => _userName;
  bool get isAdmin => _isAdmin;
  bool get isApiConnected => _isApiConnected;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadAuthStatus();
  }

  Future<void> _loadAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    _userEmail = prefs.getString('user_email') ?? '';
    _userName = prefs.getString('user_name') ?? '';
    _isAdmin = prefs.getBool('is_admin') ?? false;
    _isApiConnected = prefs.getBool('is_api_connected') ?? false;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      return false;
    }

    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    // Check if logging in as admin/staff
    final isLocalAdminCreds = (trimmedEmail.toLowerCase() == 'admin@notekeeper.com' ||
        trimmedEmail.toLowerCase() == 'admin' ||
        trimmedEmail.toLowerCase().contains('admin'));

    // 1. Try REST API Login
    final apiResult = await ApiService.loginApi(trimmedEmail, trimmedPassword);

    _isLoggedIn = true;
    _userEmail = trimmedEmail;

    if (apiResult != null) {
      _isApiConnected = true;
      final user = apiResult['user'];
      if (user != null && user is Map) {
        _userName = user['name'] ?? user['username'] ?? _userEmail.split('@')[0];
        _isAdmin = user['is_staff'] == true || user['is_superuser'] == true || user['is_admin'] == true;
      } else {
        _userName = _userEmail.split('@')[0];
        _isAdmin = isLocalAdminCreds;
      }
    } else {
      // 2. Local / Offline mode fallback
      _isApiConnected = false;
      _userName = _userEmail.contains('@') ? _userEmail.split('@')[0] : _userEmail;
      _isAdmin = isLocalAdminCreds;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('user_email', _userEmail);
    await prefs.setString('user_name', _userName);
    await prefs.setBool('is_admin', _isAdmin);
    await prefs.setBool('is_api_connected', _isApiConnected);

    notifyListeners();
    return true;
  }

  Future<bool> register(String email, String password, String name) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      return false;
    }

    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();
    final trimmedName = name.trim();

    final isLocalAdminCreds = (trimmedEmail.toLowerCase() == 'admin@notekeeper.com' ||
        trimmedEmail.toLowerCase().contains('admin'));

    final apiResult = await ApiService.registerApi(trimmedEmail, trimmedPassword, trimmedName);

    _isLoggedIn = true;
    _userEmail = trimmedEmail;

    if (apiResult != null) {
      _isApiConnected = true;
      _userName = trimmedName.isNotEmpty ? trimmedName : _userEmail.split('@')[0];
      final user = apiResult['user'];
      if (user != null && user is Map) {
        _isAdmin = user['is_staff'] == true || user['is_superuser'] == true || user['is_admin'] == true;
      } else {
        _isAdmin = isLocalAdminCreds;
      }
    } else {
      _isApiConnected = false;
      _userName = trimmedName.isNotEmpty
          ? trimmedName
          : (_userEmail.contains('@') ? _userEmail.split('@')[0] : _userEmail);
      _isAdmin = isLocalAdminCreds;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('user_email', _userEmail);
    await prefs.setString('user_name', _userName);
    await prefs.setBool('is_admin', _isAdmin);
    await prefs.setBool('is_api_connected', _isApiConnected);

    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _userEmail = '';
    _userName = '';
    _isAdmin = false;
    _isApiConnected = false;

    await ApiService.clearTokens();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.setBool('is_admin', false);
    await prefs.setBool('is_api_connected', false);

    notifyListeners();
  }
}
