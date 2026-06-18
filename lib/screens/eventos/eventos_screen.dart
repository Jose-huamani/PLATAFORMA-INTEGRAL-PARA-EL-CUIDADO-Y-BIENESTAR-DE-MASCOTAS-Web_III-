import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';
import 'evento_detalle_screen.dart';

class EventosScreen extends StatefulWidget {
  const EventosScreen({super.key});

  @override
  State<EventosScreen> createState() => _EventosScreenState();
}

class _EventosScreenState extends State<EventosScreen> {
  late Future<dynamic> _future;
  final _search = TextEditingController();
  String _query = '';
  String _type = 'Todos';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _cargar() {
    _future = ApiService.get('/eventos');
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  IconData _icono(String tipo) {
    switch (tipo) {
      case 'Feria de adopción':
        return Icons.pets;
      case 'Campaña de vacunación':
        return Icons.vaccines;
      case 'Concurso':
        return Icons.emoji_events;
      case 'Evento deportivo':
        return Icons.sports;
      default:
        return Icons.event;
    }
  }

  Color _color(String tipo) {
    switch (tipo) {
      case 'Feria de adopción':
        return Colors.green;
      case 'Campaña de vacunación':
        return Colors.blue;
      case 'Concurso':
        return Colors.orange;
      case 'Evento deportivo':
        return Colors.purple;
      default:
        return Colors.grey;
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

  List<String> _types(List eventos) {
    final values = <String>{'Todos'};
    for (final raw in eventos) {
      final item = Map<String, dynamic>.from(raw);
      final type = item['tipo_evento']?.toString();
      if (type != null && type.isNotEmpty) values.add(type);
    }
    return values.toList();
  }

  List _filtrar(List eventos) {
    final q = _query.trim().toLowerCase();
    return eventos.where((raw) {
      final item = Map<String, dynamic>.from(raw);
      final matchesText = q.isEmpty ||
          item.values.any((value) => value.toString().toLowerCase().contains(q));
      final matchesType = _type == 'Todos' || item['tipo_evento'] == _type;
      return matchesText && matchesType;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Eventos')),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString());
          }

          final eventos = _normalizar(snapshot.data);
          final filtered = _filtrar(eventos);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppSectionHeader(
                    icon: Icons.event,
                    title: 'Eventos de la comunidad',
                    subtitle: '${filtered.length} eventos visibles',
                    color: Colors.indigo,
                  ),
                  const SizedBox(height: 14),
                  AppSearchField(
                    controller: _search,
                    hint: 'Buscar evento, lugar u organizador',
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: 12),
                  AppFilterChips(
                    options: _types(eventos),
                    selected: _type,
                    onSelected: (value) => setState(() => _type = value),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    const AppEmptyState(
                      icon: Icons.event_busy,
                      title: 'Sin eventos',
                      message: 'No hay eventos que coincidan con este filtro.',
                    )
                  else
                    for (final raw in filtered)
                      Builder(
                        builder: (_) {
                          final evento = Map<String, dynamic>.from(raw);
                          final tipo = evento['tipo_evento']?.toString() ?? 'Otro';
                          final color = _color(tipo);
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: color.withOpacity(0.16),
                                child: Icon(_icono(tipo), color: color),
                              ),
                              title: Text(evento['titulo']?.toString() ?? 'Evento'),
                              subtitle: Text(
                                '$tipo\n${_fecha(evento['fecha'])} · ${evento['ubicacion'] ?? evento['lugar'] ?? 'Sin ubicación'}',
                              ),
                              isThreeLine: true,
                              trailing: const Icon(Icons.open_in_new, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EventoDetalleScreen(
                                      idEvento: int.parse(evento['id_evento'].toString()),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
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
