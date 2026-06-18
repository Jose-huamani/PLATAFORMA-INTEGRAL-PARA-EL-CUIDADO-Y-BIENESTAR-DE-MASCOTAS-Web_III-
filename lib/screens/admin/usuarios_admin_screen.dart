import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class UsuariosAdminScreen extends StatefulWidget {
  const UsuariosAdminScreen({super.key});

  @override
  State<UsuariosAdminScreen> createState() => _UsuariosAdminScreenState();
}

class _UsuariosAdminScreenState extends State<UsuariosAdminScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarUsuarios();
  }

  void _cargarUsuarios() {
    _future = ApiService.get('/admin/usuarios');
  }

  Future<void> _cambiarEstado(Map<String, dynamic> usuario) async {
    final int idUsuario = usuario['id_usuario'];
    final int estadoActual = usuario['estado'] == 1 ? 1 : 0;
    final int nuevoEstado = estadoActual == 1 ? 0 : 1;

    try {
      await ApiService.put(
        '/admin/usuarios/$idUsuario/estado',
        {
          'estado': nuevoEstado,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nuevoEstado == 1
                ? 'Usuario activado correctamente'
                : 'Usuario desactivado correctamente',
          ),
        ),
      );

      setState(_cargarUsuarios);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Color _estadoColor(dynamic estado) {
    return estado == 1 ? Colors.green : Colors.red;
  }

  String _estadoTexto(dynamic estado) {
    return estado == 1 ? 'Activo' : 'Desactivado';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios del sistema'),
      ),
      body: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
            );
          }

          final data = snapshot.data;

          final List usuarios = data is List
              ? data
              : data is Map && data['usuarios'] is List
                  ? data['usuarios']
                  : data is Map && data['data'] is List
                      ? data['data']
                      : [];

          if (usuarios.isEmpty) {
            return const Center(
              child: Text('No hay usuarios registrados'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(_cargarUsuarios);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: usuarios.length,
              itemBuilder: (context, index) {
                final usuario = Map<String, dynamic>.from(usuarios[index]);

                final nombre = usuario['nombre']?.toString() ?? 'Sin nombre';
                final correo = usuario['correo']?.toString() ?? 'Sin correo';
                final rol = usuario['rol']?.toString() ??
                    usuario['nombre_rol']?.toString() ??
                    'Sin rol';
                final estado = usuario['estado'];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _estadoColor(estado),
                      child: Text(
                        nombre.isNotEmpty ? nombre[0].toUpperCase() : '?',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      nombre,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '$correo\nRol: $rol\nEstado: ${_estadoTexto(estado)}',
                    ),
                    isThreeLine: true,
                    trailing: Switch(
                      value: estado == 1,
                      onChanged: (_) => _cambiarEstado(usuario),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}