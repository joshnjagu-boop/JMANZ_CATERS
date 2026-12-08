import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../configs/app_constants.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Sends a POST request and returns the decoded JSON.
  Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstants.apiUrl}/$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      return {
        'success': false,
        'message': 'Could not reach the server. Check your connection.',
      };
    }
  }

  /// Returns null on success, or an error message.
  Future<String?> login(String email, String password) async {
    _setLoading(true);
    final result = await _post('login.php', {
      'email': email,
      'password': password,
    });
    _setLoading(false);

    if (result['success'] == true) {
      _user = UserModel.fromJson(result['user']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(_user!.toJson()));
      notifyListeners();
      return null;
    }
    return result['message'] ?? 'Login failed';
  }

  /// Returns null on success, or an error message.
  Future<String?> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    _setLoading(true);
    final result = await _post('register.php', {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });
    _setLoading(false);

    if (result['success'] == true) return null;
    return result['message'] ?? 'Registration failed';
  }

  /// Called at app start: restores a saved login.
  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('user');
    if (saved != null) {
      _user = UserModel.fromJson(jsonDecode(saved));
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    _user = null;
    notifyListeners();
  }

  Future<String> forgotPassword(String email) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstants.apiUrl}/forgot_password.php'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data['success'] == true) {
        return data['message'] ??
            'If an account exists, a reset link has been sent.';
      }

      return data['message'] ?? 'Could not send reset link. Please try again.';
    } catch (e) {
      return 'Could not connect to the server. Please try again.';
    }
  }
}
