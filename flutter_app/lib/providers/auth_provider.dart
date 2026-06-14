import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/app_models.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user    => _user;
  bool        get loading => _loading;
  String?     get error  => _error;
  bool        get isLoggedIn => _user != null;

  // ── Init ────────────────────────────────────────────────
  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token == null) return;
    try {
      final data = await ApiService.get('/auth/me');
      _user = UserModel.fromJson(data);
      notifyListeners();
    } catch (_) {
      await prefs.remove('jwt_token');
    }
  }

  // ── Register ─────────────────────────────────────────────
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final data = await ApiService.post('/auth/register', {
        'full_name': fullName,
        'email':     email,
        'password':  password,
        if (phone != null) 'phone': phone,
      }, auth: false);
      await _persistToken(data['token']);
      _user = UserModel.fromJson(data['user']);
      return true;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  // ── Login ─────────────────────────────────────────────────
  Future<bool> login({required String email, required String password}) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final data = await ApiService.post('/auth/login', {
        'email':    email,
        'password': password,
      }, auth: false);
      await _persistToken(data['token']);
      _user = UserModel.fromJson(data['user']);
      return true;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  // ── Logout ────────────────────────────────────────────────
  Future<void> logout() async {
    try { await ApiService.post('/auth/logout', {}); } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    _user = null;
    notifyListeners();
  }

  Future<void> _persistToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  void clearError() { _error = null; notifyListeners(); }
}
