import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class AccessGuard {
  static Future<bool> requireOwner(BuildContext context) async {
    final token = await StorageService.getToken();
    final user = await StorageService.getUser();
    final role = user['rol']?.trim().toLowerCase();

    if (token != null && token.isNotEmpty && role == 'propietario') {
      return true;
    }

    if (!context.mounted) return false;

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.lock_outline),
        title: const Text('Acceso requerido'),
        content: const Text(
          'Necesitas iniciar sesión como Propietario para acceder a este servicio.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );

    return false;
  }
}
