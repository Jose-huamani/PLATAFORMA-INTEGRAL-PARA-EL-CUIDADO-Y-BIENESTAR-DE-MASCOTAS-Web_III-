import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';
import 'crear_recordatorio_screen.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  late Future<dynamic> _future;
  String _filter = 'Todos';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _future = ApiService.get('/agenda-mascotas/mis-recordatorios');
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  Future<void> _refresh() async => setState(_cargar);

  IconData _icono(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'vacuna':
        return Icons.vaccines;
      case 'medicamento':
        return Icons.medication;
      case 'cita':
        return Icons.calendar_month;
      case 'baño':
        return Icons.shower;
      case 'peluquería':
        return Icons.content_cut;
      default:
        return Icons.event_note;
    }
  }

  Color _colorTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'vacuna':
        return Colors.green;
      case 'medicamento':
        return Colors.orange;
      case 'cita':
        return Colors.blue;
      case 'baño':
      case 'peluquería':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _estadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'completado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _fecha(dynamic value) {
    final raw = value?.toString() ?? '';
    try {
      final d = DateTime.parse(raw);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return raw;
    }
  }

  bool _proximo(Map<String, dynamic> item) {
    try {
      final d = DateTime.parse(item['fecha'].toString());
      final days = d.difference(DateTime.now()).inDays;
      return days >= 0 && days <= 7;
    } catch (_) {
      return false;
    }
  }

  List _filtrar(List agenda) {
    if (_filter == 'Todos') return agenda;
    if (_filter == 'Próximos') {
      return agenda.where((raw) => _proximo(Map<String, dynamic>.from(raw))).toList();
    }
    return agenda.where((raw) {
      final item = Map<String, dynamic>.from(raw);
      return (item['tipo_recordatorio'] ?? '').toString() == _filter;
    }).toList();
  }

  Future<void> _completar(dynamic id) async {
    await ApiService.put('/agenda-mascotas/$id/completar', {});
    setState(_cargar);
  }

  Future<void> _eliminar(dynamic id) async {
    await ApiService.delete('/agenda-mascotas/$id');
    setState(_cargar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CrearRecordatorioScreen()),
          );
          setState(_cargar);
        },
      ),
      appBar: AppBar(title: const Text('Agenda Mascotas')),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString());
          }

          final agenda = _normalizar(snapshot.data);
          final filtered = _filtrar(agenda);

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppSectionHeader(
                      icon: Icons.event_note,
                      title: 'Recordatorios',
                      subtitle: '${agenda.length} recordatorios registrados',
                      color: Colors.indigo,
                    ),
                    const SizedBox(height: 12),
                    AppFilterChips(
                      options: const [
                        'Todos',
                        'Próximos',
                        'Vacuna',
                        'Cita',
                        'Medicamento',
                        'Baño',
                        'Peluquería',
                        'Otro',
                      ],
                      selected: _filter,
                      onSelected: (value) => setState(() => _filter = value),
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      const AppEmptyState(
                        icon: Icons.event_note,
                        title: 'Sin recordatorios',
                        message: 'No hay recordatorios para este filtro.',
                      )
                    else
                      for (final raw in filtered)
                        Builder(
                          builder: (_) {
                            final item = Map<String, dynamic>.from(raw);
                            final tipo = (item['tipo_recordatorio'] ?? '').toString();
                            final estado = (item['estado_recordatorio'] ?? 'Pendiente').toString();
                            final color = _colorTipo(tipo);
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: color.withOpacity(0.16),
                                  child: Icon(_icono(tipo), color: color),
                                ),
                                title: Text(item['titulo']?.toString() ?? 'Recordatorio'),
                                subtitle: Text(
                                  '${item['mascota'] ?? 'Mascota'}\n${_fecha(item['fecha'])} ${item['hora'] ?? ''}',
                                ),
                                isThreeLine: true,
                                trailing: Wrap(
                                  spacing: 8,
                                  children: [
                                    AppStatusChip(label: estado, color: _estadoColor(estado)),
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        final id = item['id_agenda'];
                                        if (value == 'completar') _completar(id);
                                        if (value == 'eliminar') _eliminar(id);
                                      },
                                      itemBuilder: (_) => [
                                        if (estado.toLowerCase() != 'completado')
                                          const PopupMenuItem(
                                            value: 'completar',
                                            child: Text('Marcar completado'),
                                          ),
                                        const PopupMenuItem(
                                          value: 'eliminar',
                                          child: Text('Eliminar'),
                                        ),
                                      ],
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
