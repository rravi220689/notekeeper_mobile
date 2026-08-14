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
  String? _errorMessage;

  bool get isLoggedIn => _isLoggedIn;
  String get userEmail => _userEmail;
  String get userName => _userName;
  bool get isAdmin => _isAdmin;
  bool get isApiConnected => _isApiConnected;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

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

  // Explicit Offline Demo Login
  Future<void> loginOfflineDemo() async {
    _isLoggedIn = true;
    _userEmail = 'demo@notekeeper.com';
    _userName = 'Demo User';
    _isAdmin = false;
    _isApiConnected = false;
    _errorMessage = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('user_email', _userEmail);
    await prefs.setString('user_name', _userName);
    await prefs.setBool('is_admin', _isAdmin);
    await prefs.setBool('is_api_connected', _isApiConnected);

    notifyListeners();
  }

  // Real REST API Login
  Future<bool> login(String email, String password) async {
    _errorMessage = null;
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    if (trimmedEmail.isEmpty || trimmedPassword.isEmpty) {
      _errorMessage = 'Please enter both email and password.';
      notifyListeners();
      return false;
    }

    final isLocalAdminCreds = (trimmedEmail.toLowerCase() == 'admin@notekeeper.com' ||
        trimmedEmail.toLowerCase() == 'admin@notekeeper.local' ||
        trimmedEmail.toLowerCase() == 'admin');

    // 1. Try REST API Login
    final apiResult = await ApiService.loginApi(trimmedEmail, trimmedPassword);

    if (apiResult != null && !apiResult.containsKey('error') && apiResult.containsKey('access')) {
      _isLoggedIn = true;
      _userEmail = trimmedEmail;
      _isApiConnected = true;
      
      final user = apiResult['user'];
      if (user != null && user is Map) {
        final fName = user['first_name'] ?? '';
        final lName = user['last_name'] ?? '';
        final fullName = '$fName $lName'.trim();
        _userName = fullName.isNotEmpty ? fullName : (_userEmail.split('@')[0]);
        _isAdmin = user['is_staff'] == true || user['is_superuser'] == true || user['is_admin'] == true;
      } else {
        _userName = _userEmail.split('@')[0];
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

    // Handle local admin env credentials fallback (if offline)
    if (isLocalAdminCreds && (trimmedPassword == 'password123' || trimmedPassword == 'Admin@12345')) {
      _isLoggedIn = true;
      _userEmail = trimmedEmail;
      _userName = 'Administrator';
      _isAdmin = true;
      _isApiConnected = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('user_email', _userEmail);
      await prefs.setString('user_name', _userName);
      await prefs.setBool('is_admin', _isAdmin);
      await prefs.setBool('is_api_connected', _isApiConnected);

      notifyListeners();
      return true;
    }

    _errorMessage = apiResult?['error'] ?? 'Invalid email or password.';
    notifyListeners();
    return false;
  }

  // Real REST API Register
  Future<bool> register(String email, String password, String firstName, String lastName) async {
    _errorMessage = null;
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();
    final trimmedFirstName = firstName.trim();
    final trimmedLastName = lastName.trim();

    if (trimmedEmail.isEmpty || trimmedPassword.isEmpty || trimmedFirstName.isEmpty) {
      _errorMessage = 'Please fill in all required fields.';
      notifyListeners();
      return false;
    }

    final apiResult = await ApiService.registerApi(trimmedEmail, trimmedPassword, trimmedFirstName, trimmedLastName);

    if (apiResult != null && !apiResult.containsKey('error')) {
      _isLoggedIn = true;
      _userEmail = trimmedEmail;
      _userName = '$trimmedFirstName $trimmedLastName'.trim();
      _isApiConnected = true;
      
      final user = apiResult['user'];
      if (user != null && user is Map) {
        _isAdmin = user['is_staff'] == true || user['is_superuser'] == true || user['is_admin'] == true;
      } else {
        _isAdmin = false;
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

    _errorMessage = apiResult?['error'] ?? 'Registration failed. Please check input.';
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _userEmail = '';
    _userName = '';
    _isAdmin = false;
    _isApiConnected = false;
    _errorMessage = null;

    await ApiService.clearTokens();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.setBool('is_admin', false);
    await prefs.setBool('is_api_connected', false);

    notifyListeners();
  }
}

