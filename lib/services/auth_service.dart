import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String correo, String password) async {
    final data = await ApiService.post(
      '/auth/login',
      {'correo': correo, 'password': password},
      auth: false,
    );

    final token = data['token'];
    final usuario = data['usuario'];

    if (token == null || usuario == null) {
      throw Exception('Respuesta de login inválida');
    }

    await StorageService.saveToken(token);
    await StorageService.saveUser(
      nombre: usuario['nombre'] ?? '',
      correo: usuario['correo'] ?? '',
      rol: usuario['rol'] ?? '',
    );

    return usuario;
  }

  static Future<void> register(Map<String, dynamic> data) async {
    await ApiService.post('/auth/register', data, auth: false);
  }

  static Future<Map<String, dynamic>> perfil() async {
    final data = await ApiService.get('/auth/perfil');
    return Map<String, dynamic>.from(data);
  }

  static Future<void> logout() async {
    await StorageService.clearSession();
  }

  static Future<void> cambiarPassword({
    required String passwordActual,
    required String passwordNueva,
  }) async {
    await ApiService.put('/auth/cambiar-password', {
      'password_actual': passwordActual,
      'password_nueva': passwordNueva,
    });
  }

  static Future<dynamic> recuperarPassword(String correo) async {
    return ApiService.post('/auth/recuperar-password', {'correo': correo}, auth: false);
  }

  static Future<void> restablecerPassword({
    required String correo,
    required String codigo,
    required String passwordNueva,
  }) async {
    await ApiService.post('/auth/restablecer-password', {
      'correo': correo,
      'codigo_recuperacion': codigo,
      'password_nueva': passwordNueva,
    }, auth: false);
  }
}
