import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';

class NotificacionesScreen extends StatefulWidget {
  const NotificacionesScreen({super.key});

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  late Future<dynamic> _future;
  String _filter = 'Todas';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _future = ApiService.get('/notificaciones/mis-notificaciones');
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  Future<void> _refresh() async => setState(_cargar);

  IconData _iconoTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'cita':
        return Icons.calendar_month;
      case 'adopción':
      case 'adopcion':
        return Icons.favorite;
      case 'pedido':
        return Icons.shopping_cart;
      case 'reserva':
        return Icons.hotel;
      case 'donación':
      case 'donacion':
        return Icons.volunteer_activism;
      case 'emergencia':
        return Icons.warning;
      default:
        return Icons.notifications;
    }
  }

  Color _colorTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'cita':
        return Colors.blue;
      case 'adopción':
      case 'adopcion':
        return Colors.red;
      case 'pedido':
        return Colors.orange;
      case 'reserva':
        return Colors.green;
      case 'donación':
      case 'donacion':
        return Colors.purple;
      case 'emergencia':
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }

  bool _leida(Map<String, dynamic> item) {
    return item['leida'] == 1 || item['leida'] == true;
  }

  List _filtrar(List items) {
    if (_filter == 'Todas') return items;
    if (_filter == 'No leídas') {
      return items.where((raw) => !_leida(Map<String, dynamic>.from(raw))).toList();
    }
    if (_filter == 'Leídas') {
      return items.where((raw) => _leida(Map<String, dynamic>.from(raw))).toList();
    }
    return items.where((raw) {
      final item = Map<String, dynamic>.from(raw);
      return (item['tipo'] ?? '').toString().toLowerCase() == _filter.toLowerCase();
    }).toList();
  }

  Future<void> _marcarLeida(dynamic id) async {
    await ApiService.put('/notificaciones/$id/leida', {});
    setState(_cargar);
  }

  Future<void> _marcarTodas() async {
    await ApiService.put('/notificaciones/marcar-todas-leidas', {});
    setState(_cargar);
  }

  Future<void> _eliminar(dynamic id) async {
    await ApiService.delete('/notificaciones/$id');
    setState(_cargar);
  }

  String _fecha(dynamic value) {
    final raw = value?.toString() ?? '';
    try {
      final dt = DateTime.parse(raw);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw;
    }
  }

  void _showDetail(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSectionHeader(
                  icon: _iconoTipo((item['tipo'] ?? '').toString()),
                  title: item['titulo']?.toString() ?? 'Notificación',
                  subtitle: _fecha(item['fecha_envio']),
                  color: _colorTipo((item['tipo'] ?? '').toString()),
                ),
                const SizedBox(height: 12),
                Text(item['mensaje']?.toString() ?? ''),
              ],
            ),
          ),
        ),
      ),
    );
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
            onPressed: _marcarTodas,
          ),
        ],
      ),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString());
          }

          final notifications = _normalizar(snapshot.data);
          final filtered = _filtrar(notifications);
          final unread = notifications
              .where((raw) => !_leida(Map<String, dynamic>.from(raw)))
              .length;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppSectionHeader(
                      icon: Icons.notifications,
                      title: 'Bandeja interna',
                      subtitle: '$unread sin leer de ${notifications.length} notificaciones',
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 12),
                    AppFilterChips(
                      options: const [
                        'Todas',
                        'No leídas',
                        'Leídas',
                        'Cita',
                        'Pedido',
                        'Reserva',
                        'Adopción',
                        'Emergencia',
                      ],
                      selected: _filter,
                      onSelected: (value) => setState(() => _filter = value),
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      const AppEmptyState(
                        icon: Icons.notifications_none,
                        title: 'Sin notificaciones',
                        message: 'No hay notificaciones para este filtro.',
                      )
                    else
                      for (final raw in filtered)
                        Builder(
                          builder: (_) {
                            final item = Map<String, dynamic>.from(raw);
                            final tipo = (item['tipo'] ?? 'Sistema').toString();
                            final leida = _leida(item);
                            final color = _colorTipo(tipo);
                            return Card(
                              color: leida ? null : color.withOpacity(0.08),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: color.withOpacity(0.16),
                                  child: Icon(_iconoTipo(tipo), color: color),
                                ),
                                title: Text(
                                  item['titulo']?.toString() ?? 'Notificación',
                                  style: TextStyle(
                                    fontWeight: leida ? FontWeight.normal : FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${item['mensaje'] ?? ''}\n${_fecha(item['fecha_envio'])}',
                                ),
                                isThreeLine: true,
                                onTap: () => _showDetail(item),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    final id = item['id_notificacion'];
                                    if (value == 'leer') _marcarLeida(id);
                                    if (value == 'eliminar') _eliminar(id);
                                  },
                                  itemBuilder: (_) => [
                                    if (!leida)
                                      const PopupMenuItem(
                                        value: 'leer',
                                        child: Text('Marcar leída'),
                                      ),
                                    const PopupMenuItem(
                                      value: 'eliminar',
                                      child: Text('Eliminar'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
