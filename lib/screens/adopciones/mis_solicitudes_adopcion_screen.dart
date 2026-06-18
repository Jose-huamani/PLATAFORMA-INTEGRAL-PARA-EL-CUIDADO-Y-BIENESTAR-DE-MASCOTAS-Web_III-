import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class MisSolicitudesAdopcionScreen extends StatefulWidget {
  const MisSolicitudesAdopcionScreen({super.key});

  @override
  State<MisSolicitudesAdopcionScreen> createState() =>
      _MisSolicitudesAdopcionScreenState();
}

class _MisSolicitudesAdopcionScreenState
    extends State<MisSolicitudesAdopcionScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarSolicitudes();
  }

  void _cargarSolicitudes() {
    _future = ApiService.get('/solicitudes-adopcion/mis-solicitudes');
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['solicitudes'] is List) {
      return data['solicitudes'];
    }

    if (data is Map && data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  String _texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    final texto = valor.toString();
    return texto.trim().isEmpty ? 'No registrado' : texto;
  }

  Color _estadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'aprobada':
        return Colors.green;
      case 'rechazada':
        return Colors.red;
      case 'cancelada':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  Future<void> _cancelarSolicitud(Map<String, dynamic> solicitud) async {
    final idSolicitud = solicitud['id_solicitud'];

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar solicitud'),
        content: const Text('¿Seguro que deseas cancelar esta solicitud?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await ApiService.put(
        '/solicitudes-adopcion/$idSolicitud/cancelar',
        {},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud cancelada correctamente'),
        ),
      );

      setState(_cargarSolicitudes);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _refrescar() async {
    setState(_cargarSolicitudes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis solicitudes'),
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

          final solicitudes = _normalizarLista(snapshot.data);

          if (solicitudes.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No tienes solicitudes de adopción'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: solicitudes.length,
              itemBuilder: (context, index) {
                final solicitud = Map<String, dynamic>.from(solicitudes[index]);

                final mascota = _texto(
                  solicitud['nombre_mascota'] ??
                      solicitud['mascota'] ??
                      solicitud['nombre'],
                );

                final refugio = _texto(
                  solicitud['nombre_refugio'] ?? solicitud['refugio'],
                );

                final motivo = _texto(solicitud['motivo']);
                final estado = _texto(solicitud['estado']);
                final fecha = _texto(
                  solicitud['fecha_solicitud'] ?? solicitud['creado_en'],
                );

                final colorEstado = _estadoColor(estado);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colorEstado.withOpacity(0.15),
                              child: Icon(
                                Icons.favorite,
                                color: colorEstado,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                mascota,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: colorEstado.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                estado,
                                style: TextStyle(
                                  color: colorEstado,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        _InfoLine(
                          icon: Icons.home_work,
                          label: 'Refugio',
                          value: refugio,
                        ),
                        _InfoLine(
                          icon: Icons.notes,
                          label: 'Motivo',
                          value: motivo,
                        ),
                        _InfoLine(
                          icon: Icons.date_range,
                          label: 'Fecha',
                          value: fecha,
                        ),

                        if (estado.toLowerCase() == 'pendiente') ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: () => _cancelarSolicitud(solicitud),
                              icon: const Icon(Icons.cancel),
                              label: const Text('Cancelar solicitud'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                              ),
                            ),
                          ),
                        ],
                      ],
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

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}