import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';
import 'crear_recordatorio_screen.dart';
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _future = ApiService.get(
      '/agenda-mascotas/mis-recordatorios',
    );
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  Future<void> refresh() async {
    setState(_cargar);
  }

  IconData icono(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'vacuna':
        return Icons.vaccines;

      case 'medicamento':
        return Icons.medication;

      case 'cita':
        return Icons.calendar_month;

      case 'baño':
        return Icons.shower;

      default:
        return Icons.event_note;
    }
  }

  Color colorTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'vacuna':
        return Colors.green;

      case 'medicamento':
        return Colors.orange;

      case 'cita':
        return Colors.blue;

      case 'baño':
        return Colors.purple;

      default:
        return Colors.grey;
    }
  }

  String fechaBonita(String fecha) {
    try {
      final d = DateTime.parse(fecha);

      return "${d.day}/${d.month}/${d.year}";
    } catch (_) {
      return fecha;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        floatingActionButton:
    FloatingActionButton(
  child: const Icon(Icons.add),

  onPressed: () async {

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const CrearRecordatorioScreen(),
      ),
    );

    setState(_cargar);
  },
),
      appBar: AppBar(
        title: const Text('Agenda Mascotas'),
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

          final agenda =
              _normalizar(snapshot.data);

          if (agenda.isEmpty) {
            return const Center(
              child: Text(
                'No tienes recordatorios',
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: agenda.length,
              itemBuilder: (context, index) {
                final item =
                    Map<String, dynamic>.from(
                  agenda[index],
                );

                final tipo =
                    item['tipo_recordatorio'] ?? '';

                final color =
                    colorTipo(tipo);

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          color.withOpacity(0.15),
                      child: Icon(
                        icono(tipo),
                        color: color,
                      ),
                    ),

                    title: Text(
                      item['titulo'] ?? '',
                    ),

                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          item['mascota'] ?? '',
                        ),

                        Text(
                          fechaBonita(
                            item['fecha'],
                          ),
                        ),

Row(
  children: [

    Text(
      item['hora'] ?? '',
    ),

    const SizedBox(width: 10),

    Chip(
      label: Text(
        item['estado_recordatorio'] ?? '',
      ),
    ),
  ],
),
                      ],
                    ),

trailing: PopupMenuButton(
  itemBuilder: (_) => [

    if ((item['estado_recordatorio'] ?? '')
            .toString()
            .toLowerCase() !=
        'completado')

      const PopupMenuItem(
        value: 'completar',
        child: Text('Marcar completado'),
      ),

    const PopupMenuItem(
      value: 'eliminar',
      child: Text('Eliminar'),
    ),
  ],

  onSelected: (value) async {

    final id = item['id_agenda'];

    if (value == 'completar') {

      await ApiService.put(
        '/agenda-mascotas/$id/completar',
        {},
      );

      setState(_cargar);
    }

    if (value == 'eliminar') {

      await ApiService.delete(
        '/agenda-mascotas/$id',
      );

      setState(_cargar);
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