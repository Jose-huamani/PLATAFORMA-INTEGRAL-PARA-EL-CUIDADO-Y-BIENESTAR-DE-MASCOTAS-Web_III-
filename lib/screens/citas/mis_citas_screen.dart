import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class MisCitasScreen extends StatefulWidget {
  const MisCitasScreen({super.key});

  @override
  State<MisCitasScreen> createState() => _MisCitasScreenState();
}

class _MisCitasScreenState extends State<MisCitasScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarCitas();
  }

  void _cargarCitas() {
    _future = ApiService.get('/citas-veterinarias/mis-citas');
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['citas'] is List) {
      return data['citas'];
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
      case 'confirmada':
        return Colors.green;
      case 'cancelada':
        return Colors.red;
      case 'finalizada':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Future<void> _cancelarCita(Map<String, dynamic> cita) async {
    final idCita = cita['id_cita'];

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar cita'),
        content: const Text('¿Seguro que deseas cancelar esta cita?'),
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
        '/citas-veterinarias/$idCita/cancelar',
        {},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cita cancelada correctamente'),
        ),
      );

      setState(_cargarCitas);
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
    setState(_cargarCitas);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis citas'),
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

          final citas = _normalizarLista(snapshot.data);

          if (citas.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No tienes citas registradas'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: citas.length,
              itemBuilder: (context, index) {
                final cita = Map<String, dynamic>.from(citas[index]);

                final mascota = _texto(
                  cita['nombre_mascota'] ?? cita['mascota'] ?? cita['nombre'],
                );

                final veterinaria = _texto(
                  cita['nombre_veterinaria'] ?? cita['veterinaria'],
                );

                final veterinario = _texto(
                  cita['nombre_veterinario'] ?? cita['veterinario'],
                );

                final fecha = _texto(cita['fecha']);
                final hora = _texto(cita['hora']);
                final motivo = _texto(cita['motivo']);
                final estado = _texto(cita['estado']);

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
                                Icons.calendar_month,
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
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        _InfoLine(
                          icon: Icons.local_hospital,
                          label: 'Veterinaria',
                          value: veterinaria,
                        ),
                        _InfoLine(
                          icon: Icons.person,
                          label: 'Veterinario',
                          value: veterinario,
                        ),
                        _InfoLine(
                          icon: Icons.date_range,
                          label: 'Fecha',
                          value: fecha,
                        ),
                        _InfoLine(
                          icon: Icons.access_time,
                          label: 'Hora',
                          value: hora,
                        ),
                        _InfoLine(
                          icon: Icons.notes,
                          label: 'Motivo',
                          value: motivo,
                        ),

                        if (estado.toLowerCase() == 'pendiente' ||
                            estado.toLowerCase() == 'confirmada') ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: () => _cancelarCita(cita),
                              icon: const Icon(Icons.cancel),
                              label: const Text('Cancelar cita'),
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
          Icon(
            icon,
            size: 18,
            color: Colors.grey,
          ),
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