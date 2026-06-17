import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  // Android emulator → 10.0.2.2 | Physical device → your LAN IP
  static String baseUrl = 'http://10.0.2.2:3001/api';
}

class ApiService {
  static Future<String?> _token() async =>
      (await SharedPreferences.getInstance()).getString('jwt_token');

  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final t = await _token();
      if (t != null) h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  static Future<dynamic> get(String path) async {
    try {
      final r = await http
          .get(Uri.parse('${ApiConfig.baseUrl}$path'), headers: await _headers())
          .timeout(const Duration(seconds: 8));
      return _parse(r);
    } catch (_) {
      return null;
    }
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body,
      {bool auth = true}) async {
    try {
      final r = await http
          .post(Uri.parse('${ApiConfig.baseUrl}$path'),
              headers: await _headers(auth: auth), body: jsonEncode(body))
          .timeout(const Duration(seconds: 8));
      return _parse(r);
    } catch (_) {
      return null;
    }
  }

  static Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    try {
      final r = await http
          .patch(Uri.parse('${ApiConfig.baseUrl}$path'),
              headers: await _headers(), body: jsonEncode(body))
          .timeout(const Duration(seconds: 8));
      return _parse(r);
    } catch (_) {
      return null;
    }
  }

  static Future<dynamic> delete(String path) async {
    try {
      final r = await http
          .delete(Uri.parse('${ApiConfig.baseUrl}$path'), headers: await _headers())
          .timeout(const Duration(seconds: 8));
      return _parse(r);
    } catch (_) {
      return null;
    }
  }

  static dynamic _parse(http.Response r) {
    final b = jsonDecode(r.body);
    if (r.statusCode >= 200 && r.statusCode < 300) return b;
    return null;
  }
}
