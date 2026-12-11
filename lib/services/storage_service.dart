import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static Future<void> saveSession(String token) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('token', token);
    await prefs.setBool('rememberMe', true);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('token');
  }

  static Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool('rememberMe') ?? false;
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('rememberMe');
  }
}