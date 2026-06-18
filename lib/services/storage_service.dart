import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String tokenKey = 'pethome_token';
  static const String userNameKey = 'pethome_user_name';
  static const String userRoleKey = 'pethome_user_role';
  static const String userEmailKey = 'pethome_user_email';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  static Future<void> saveUser({
    required String nombre,
    required String correo,
    required String rol,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userNameKey, nombre);
    await prefs.setString(userEmailKey, correo);
    await prefs.setString(userRoleKey, rol);
  }

  static Future<Map<String, String?>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nombre': prefs.getString(userNameKey),
      'correo': prefs.getString(userEmailKey),
      'rol': prefs.getString(userRoleKey),
    };
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userNameKey);
    await prefs.remove(userEmailKey);
    await prefs.remove(userRoleKey);
  }
}
