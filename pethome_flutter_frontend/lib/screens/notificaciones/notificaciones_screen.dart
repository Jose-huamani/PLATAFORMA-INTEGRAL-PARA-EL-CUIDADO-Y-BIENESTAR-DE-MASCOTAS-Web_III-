import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';

class NotificacionesScreen extends StatefulWidget {
  const NotificacionesScreen({super.key});

  @override
  State<NotificacionesScreen> createState() =>
      _NotificacionesScreenState();
}

class _NotificacionesScreenState
    extends State<NotificacionesScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _future =
        ApiService.get('/notificaciones/mis-notificaciones');
  }

List _normalizar(dynamic data) {

  if (data is List) {
    return data;
  }

  if (data is Map && data['data'] is List) {
    return data['data'];
  }

  return [];
}

  Future<void> refresh() async {
    setState(_cargar);
  }

  IconData iconoTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'cita':
        return Icons.calendar_month;

      case 'adopción':
        return Icons.favorite;

      case 'pedido':
        return Icons.shopping_cart;

      case 'reserva':
        return Icons.hotel;

      case 'donación':
        return Icons.volunteer_activism;

      default:
        return Icons.notifications;
    }
  }

  Color colorTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'cita':
        return Colors.blue;

      case 'adopción':
        return Colors.red;

      case 'pedido':
        return Colors.orange;

      case 'reserva':
        return Colors.green;

      case 'donación':
        return Colors.purple;

      default:
        return Colors.grey;
    }
  }

  Future<void> marcarLeida(int id) async {
    try {
      await ApiService.put(
        '/notificaciones/$id/leida',
        {},
      );

      setState(_cargar);
    } catch (_) {}
  }

  Future<void> marcarTodas() async {
    try {
      await ApiService.put(
        '/notificaciones/marcar-todas-leidas',
        {},
      );

      setState(_cargar);
    } catch (_) {}
  }

  Future<void> eliminar(int id) async {
    try {
      await ApiService.delete(
        '/notificaciones/$id',
      );

      setState(_cargar);
    } catch (_) {}
  }

  String fechaBonita(String fecha) {
    try {
      final dt = DateTime.parse(fecha);

      return
          '${dt.day}/${dt.month}/${dt.year} '
          '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return fecha;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Marcar todas',
            onPressed: marcarTodas,
          ),
        ],
      ),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString(),
            );
          }

          final notificaciones =
              _normalizar(snapshot.data);

          if (notificaciones.isEmpty) {
            return const Center(
              child: Text(
                'No tienes notificaciones',
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notificaciones.length,
              itemBuilder: (context, index) {
                final n =
                    Map<String, dynamic>.from(
                  notificaciones[index],
                );

                final id =
                    n['id_notificacion'];

                final titulo =
                    n['titulo'] ?? '';

                final mensaje =
                    n['mensaje'] ?? '';

                final tipo =
                    n['tipo'] ?? 'Sistema';

                final leida =
                    n['leida'] == 1;

                final fecha =
                    n['fecha_envio'] ?? '';

                return Card(
                  color: leida
                      ? null
                      : Colors.blue.withOpacity(
                          0.08,
                        ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          colorTipo(tipo)
                              .withOpacity(
                            0.15,
                          ),
                      child: Icon(
                        iconoTipo(tipo),
                        color:
                            colorTipo(tipo),
                      ),
                    ),

                    title: Text(
                      titulo,
                      style: TextStyle(
                        fontWeight:
                            leida
                                ? FontWeight.normal
                                : FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        const SizedBox(
                          height: 5,
                        ),

                        Text(mensaje),

                        const SizedBox(
                          height: 5,
                        ),

                        Text(
                          fechaBonita(
                            fecha,
                          ),
                          style:
                              const TextStyle(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    trailing: PopupMenuButton(
                      itemBuilder:
                          (context) => [
                        if (!leida)
                          const PopupMenuItem(
                            value: 'leer',
                            child: Text(
                              'Marcar leída',
                            ),
                          ),

                        const PopupMenuItem(
                          value: 'eliminar',
                          child: Text(
                            'Eliminar',
                          ),
                        ),
                      ],
                      onSelected: (
                        value,
                      ) {
                        if (value ==
                            'leer') {
                          marcarLeida(
                            id,
                          );
                        }

                        if (value ==
                            'eliminar') {
                          eliminar(id);
                        }
                      },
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