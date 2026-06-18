import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';

class VacunasScreen extends StatefulWidget {
  final int idMascota;

  const VacunasScreen({super.key, required this.idMascota});

  @override
  State<VacunasScreen> createState() => _VacunasScreenState();
}

class _VacunasScreenState extends State<VacunasScreen> {
  late Future<dynamic> _future;
  final _search = TextEditingController();
  String _query = '';
  String _filter = 'Todas';

  @override
  void initState() {
    super.initState();
    _future = ApiService.get('/vacunas/mascota/${widget.idMascota}');
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  String _texto(dynamic value) {
    if (value == null) return 'No registrado';
    final text = value.toString().trim();
    return text.isEmpty ? 'No registrado' : text;
  }

  String _fecha(dynamic value) {
    final raw = _texto(value);
    try {
      final d = DateTime.parse(raw);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return raw;
    }
  }

  bool _pronto(dynamic value) {
    try {
      final d = DateTime.parse(value.toString());
      final days = d.difference(DateTime.now()).inDays;
      return days >= 0 && days <= 30;
    } catch (_) {
      return false;
    }
  }

  List _filtrar(List items) {
    final q = _query.trim().toLowerCase();
    return items.where((raw) {
      final item = Map<String, dynamic>.from(raw);
      final matchesText = q.isEmpty ||
          item.values.any((value) => value.toString().toLowerCase().contains(q));
      final matchesFilter = _filter == 'Todas' ||
          (_filter == 'Próximas' && _pronto(item['proxima_dosis']));
      return matchesText && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vacunas')),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString());
          }

          final vacunas = _normalizar(snapshot.data);
          final filtered = _filtrar(vacunas);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppSectionHeader(
                    icon: Icons.vaccines,
                    title: 'Control de vacunas',
                    subtitle: '${vacunas.length} vacunas registradas',
                    color: Colors.green,
                  ),
                  const SizedBox(height: 14),
                  AppSearchField(
                    controller: _search,
                    hint: 'Buscar vacuna o veterinaria',
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: 12),
                  AppFilterChips(
                    options: const ['Todas', 'Próximas'],
                    selected: _filter,
                    onSelected: (value) => setState(() => _filter = value),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    const AppEmptyState(
                      icon: Icons.vaccines,
                      title: 'Sin vacunas',
                      message: 'No se encontraron vacunas con este filtro.',
                    )
                  else
                    for (final raw in filtered)
                      Builder(
                        builder: (_) {
                          final item = Map<String, dynamic>.from(raw);
                          final alert = _pronto(item['proxima_dosis']);
                          final color = alert ? Colors.orange : Colors.green;
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: color.withOpacity(0.16),
                                child: Icon(Icons.vaccines, color: color),
                              ),
                              title: Text(_texto(item['nombre_vacuna'])),
                              subtitle: Text(
                                'Aplicada: ${_fecha(item['fecha_aplicacion'])}\nPróxima: ${_fecha(item['proxima_dosis'])}',
                              ),
                              isThreeLine: true,
                              trailing: AppStatusChip(
                                label: alert ? 'Próxima' : 'Al día',
                                color: color,
                              ),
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
