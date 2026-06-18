import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = AuthService.perfil();
  }

  String _texto(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'No registrado';
    }
    return value.toString();
  }

  List<MapEntry<String, dynamic>> _visibleEntries(Map<String, dynamic> user) {
    const hidden = {
      'id_usuario',
      'id_rol',
      'password',
      'estado',
      'foto',
      'creado_en',
      'actualizado_en',
    };

    return user.entries.where((entry) => !hidden.contains(entry.key)).toList();
  }

  String _label(String key) {
    const labels = {
      'nombre': 'Nombre',
      'correo': 'Correo',
      'telefono': 'Teléfono',
      'direccion': 'Dirección',
      'rol': 'Rol',
    };

    return labels[key] ?? key.replaceAll('_', ' ');
  }

  IconData _icon(String key) {
    switch (key) {
      case 'nombre':
        return Icons.person;
      case 'correo':
        return Icons.email;
      case 'telefono':
        return Icons.phone;
      case 'direccion':
        return Icons.location_on;
      case 'rol':
        return Icons.verified_user;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) return AppError(message: snapshot.error.toString());
          final user = snapshot.data ?? {};
          final entries = _visibleEntries(user);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppSectionHeader(
                    icon: Icons.person,
                    title: _texto(user['nombre']),
                    subtitle:
                        'Cuenta ${_texto(user['rol']).toLowerCase()} en PetHome',
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Información de cuenta',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  for (final entry in entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppInfoTile(
                        icon: _icon(entry.key),
                        label: _label(entry.key),
                        value: _texto(entry.value),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline, color: Colors.grey),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'La edición de perfil se habilitará solo con endpoints compatibles para evitar datos inconsistentes.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
