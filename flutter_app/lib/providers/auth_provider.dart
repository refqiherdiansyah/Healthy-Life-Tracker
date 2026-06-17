import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/app_models.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user    => _user;
  bool       get loading => _loading;
  String?    get error   => _error;
  bool       get loggedIn => _user != null;

  Future<void> tryAutoLogin() async {
    final p = await SharedPreferences.getInstance();
    final t = p.getString('jwt_token');
    if (t == null) return;
    try {
      final data = await ApiService.get('/auth/me');
      if (data != null) _user = UserModel.fromJson(data);
    } catch (_) {
      await p.remove('jwt_token');
    }
    notifyListeners();
  }

  Future<bool> register({
    required String fullName, required String email, required String password,
  }) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final data = await ApiService.post('/auth/register',
          {'full_name': fullName, 'email': email, 'password': password}, auth: false);
      if (data == null) throw Exception('Registration failed. Check your connection.');
      await _persist(data['token']);
      _user = UserModel.fromJson(data['user']);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception:', '').trim();
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final data = await ApiService.post('/auth/login',
          {'email': email, 'password': password}, auth: false);
      if (data == null) throw Exception('Login failed. Check email/password.');
      await _persist(data['token']);
      _user = UserModel.fromJson(data['user']);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception:', '').trim();
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  // Offline/demo login when no backend
  void loginOffline(String name, String email) {
    _user = UserModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      fullName: name, email: email, isAdmin: false, createdAt: DateTime.now());
    notifyListeners();
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('jwt_token');
    _user = null; notifyListeners();
  }

  Future<void> _persist(String token) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('jwt_token', token);
  }

  void clearError() { _error = null; notifyListeners(); }
}
