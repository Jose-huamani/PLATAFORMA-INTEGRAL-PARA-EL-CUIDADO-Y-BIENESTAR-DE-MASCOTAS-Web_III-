import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';

class HistorialMedicoScreen extends StatefulWidget {
  final int idMascota;

  const HistorialMedicoScreen({super.key, required this.idMascota});

  @override
  State<HistorialMedicoScreen> createState() => _HistorialMedicoScreenState();
}

class _HistorialMedicoScreenState extends State<HistorialMedicoScreen> {
  late Future<dynamic> _future;
  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = ApiService.get('/historial-medico/mascota/${widget.idMascota}');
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

  String _fecha(String fecha) {
    try {
      final d = DateTime.parse(fecha);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return fecha;
    }
  }

  List _filtrar(List items) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((raw) {
      final item = Map<String, dynamic>.from(raw);
      return item.values.any((value) => value.toString().toLowerCase().contains(q));
    }).toList();
  }

  void _showDetail(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSectionHeader(
                  icon: Icons.medical_services,
                  title: 'Consulta ${_fecha(_texto(item['fecha_consulta']))}',
                  subtitle: _texto(item['veterinario']),
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                AppInfoTile(icon: Icons.description, label: 'Diagnóstico', value: _texto(item['diagnostico'])),
                const SizedBox(height: 10),
                AppInfoTile(icon: Icons.healing, label: 'Tratamiento', value: _texto(item['tratamiento'])),
                const SizedBox(height: 10),
                AppInfoTile(icon: Icons.receipt_long, label: 'Receta', value: _texto(item['receta'])),
                const SizedBox(height: 10),
                AppInfoTile(icon: Icons.notes, label: 'Observaciones', value: _texto(item['observaciones'])),
                const SizedBox(height: 10),
                AppInfoTile(icon: Icons.local_hospital, label: 'Veterinaria', value: _texto(item['veterinaria'])),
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
      appBar: AppBar(title: const Text('Historial Médico')),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString());
          }

          final historial = _normalizar(snapshot.data);
          final filtered = _filtrar(historial);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppSectionHeader(
                    icon: Icons.medical_services,
                    title: 'Historial de salud',
                    subtitle: '${historial.length} registros médicos disponibles',
                    color: Colors.red,
                  ),
                  const SizedBox(height: 14),
                  AppSearchField(
                    controller: _search,
                    hint: 'Buscar diagnóstico, veterinario o tratamiento',
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    const AppEmptyState(
                      icon: Icons.medical_services,
                      title: 'Sin historial médico',
                      message: 'Aún no existen registros para esta mascota.',
                    )
                  else
                    for (final raw in filtered)
                      Builder(
                        builder: (_) {
                          final item = Map<String, dynamic>.from(raw);
                          return Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.medical_services),
                              ),
                              title: Text(_fecha(_texto(item['fecha_consulta']))),
                              subtitle: Text(
                                '${_texto(item['diagnostico'])}\n${_texto(item['veterinaria'])}',
                              ),
                              isThreeLine: true,
                              trailing: const Icon(Icons.open_in_new, size: 16),
                              onTap: () => _showDetail(item),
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
