import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized Mubnex Backend Client.
/// NOTE: Zero AI/TTS API keys are stored in this APK.
/// Admin enters API keys ONCE in the Main Admin Portal.
class BackendApiService {
  // Replace with your deployed Render / Railway / VPS HTTPS URL
  static const String baseUrl = 'https://your-mubnex-backend.onrender.com';

  static Future<Map<String, dynamic>> registerOrLogin({
    required String name,
    required String dob,
    required String aiName,
    required String email,
    required String phone,
    required String password,
    required String location,
    required String appVersion,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'dob': dob,
        'aiName': aiName,
        'email': email,
        'phone': phone,
        'password': password,
        'location': location,
        'device': 'Android Mobile',
        'version': appVersion,
      }),
    );
    final data = jsonDecode(res.body);
    if (data['token'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['token']);
    }
    return data;
  }

  static Future<String> sendAiMessage({
    required String message,
    required String userName,
    required String dob,
    required String aiName,
    required String voiceLang,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final res = await http.post(
      Uri.parse('$baseUrl/api/ai/chat'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'message': message,
        'userName': userName,
        'dob': dob,
        'aiName': aiName,
        'language': voiceLang,
      }),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['reply'] ?? 'No response received.';
    }
    return 'Backend connection error (${res.statusCode}). Please check server.';
  }

  static Future<Map<String, dynamic>?> checkForUpdates(String currentVersion) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/updates/latest'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['version'] != null && data['version'] != currentVersion) {
          return data;
        }
      }
    } catch (_) {}
    return null;
  }
}
