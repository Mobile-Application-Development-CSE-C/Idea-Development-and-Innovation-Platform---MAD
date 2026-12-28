import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

/// Persists auth token, current user, and backend URL.
class SessionService {
  static String get defaultBaseUrl {
    const defined = String.fromEnvironment('API_URL');
    if (defined.isNotEmpty) return defined;

    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:5000/api';
      default:
        return 'http://localhost:5000/api';
    }
  }

  static Future<Map<String, dynamic>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('ideaspace_session');

      if (raw == null) return {};

      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  static Future<void> saveSession({
    required String token,
    required UserModel user,
    String? baseUrl,
  }) async {
    final existing = await load();

    final payload = {
      ...existing,
      'token': token,
      'user': user.toJson(),
      if (baseUrl != null) 'baseUrl': baseUrl,
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ideaspace_session', jsonEncode(payload));
  }

  static Future<void> saveBaseUrl(String baseUrl) async {
    final existing = await load();
    existing['baseUrl'] = baseUrl;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ideaspace_session', jsonEncode(existing));
  }

  static Future<void> clearSession() async {
    final existing = await load();
    existing.remove('token');
    existing.remove('user');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ideaspace_session', jsonEncode(existing));
  }
}
