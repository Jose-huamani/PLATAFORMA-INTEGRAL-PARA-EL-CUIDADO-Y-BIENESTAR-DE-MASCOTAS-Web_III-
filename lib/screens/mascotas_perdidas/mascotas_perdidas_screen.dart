import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/access_guard.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';
import 'crear_reporte_screen.dart';
import 'mis_reportes_screen.dart';

class MascotasPerdidasScreen extends StatefulWidget {
  const MascotasPerdidasScreen({super.key});

  @override
  State<MascotasPerdidasScreen> createState() => _MascotasPerdidasScreenState();
}

class _MascotasPerdidasScreenState extends State<MascotasPerdidasScreen> {
  late Future<dynamic> _future;
  final _search = TextEditingController();
  String _query = '';
  String _species = 'Todas';

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _cargarReportes() {
    _future = ApiService.get('/mascotas-perdidas');
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['reportes'] is List) return data['reportes'];
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  String _texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    final text = valor.toString().trim();
    return text.isEmpty ? 'No registrado' : text;
  }

  Color _estadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'perdida':
      case 'perdido':
        return Colors.deepOrange;
      case 'encontrada':
      case 'encontrado':
        return Colors.green;
      case 'cancelada':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Future<void> _refresh() async => setState(_cargarReportes);

  List<String> _speciesOptions(List reportes) {
    final values = <String>{'Todas'};
    for (final raw in reportes) {
      final item = Map<String, dynamic>.from(raw);
      final species = _texto(item['especie']);
      if (species != 'No registrado') values.add(species);
    }
    return values.toList();
  }

  List _filtrar(List reportes) {
    final q = _query.trim().toLowerCase();
    return reportes.where((raw) {
      final item = Map<String, dynamic>.from(raw);
      final matchesText = q.isEmpty ||
          item.values.any((value) => value.toString().toLowerCase().contains(q));
      final matchesSpecies =
          _species == 'Todas' || _texto(item['especie']) == _species;
      return matchesText && matchesSpecies;
    }).toList();
  }

  void _showDetail(Map<String, dynamic> item) {
    final estado = _texto(item['estado_reporte'] ?? item['estado']);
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
                  icon: Icons.search,
                  title: _texto(item['nombre_mascota']),
                  subtitle: 'Reporte ${estado.toLowerCase()}',
                  color: _estadoColor(estado),
                ),
                const SizedBox(height: 12),
                AppInfoTile(icon: Icons.pets, label: 'Especie', value: _texto(item['especie'])),
                const SizedBox(height: 10),
                AppInfoTile(icon: Icons.badge, label: 'Raza', value: _texto(item['raza'])),
                const SizedBox(height: 10),
                AppInfoTile(icon: Icons.location_on, label: 'Ubicación', value: _texto(item['direccion_perdida'] ?? item['ubicacion'])),
                const SizedBox(height: 10),
                AppInfoTile(icon: Icons.phone, label: 'Contacto', value: _texto(item['telefono_contacto'] ?? item['telefono'])),
                const SizedBox(height: 10),
                AppInfoTile(icon: Icons.description, label: 'Descripción', value: _texto(item['descripcion'])),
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
        title: const Text('Mascotas Perdidas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment),
            tooltip: 'Mis reportes',
            onPressed: () async {
              if (!await AccessGuard.requireOwner(context)) return;
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MisReportesScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (!await AccessGuard.requireOwner(context)) return;
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CrearReporteScreen()),
          );
          setState(_cargarReportes);
        },
        icon: const Icon(Icons.add),
        label: const Text('Reporte'),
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

          final reportes = _normalizar(snapshot.data);
          final filtered = _filtrar(reportes);

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppSectionHeader(
                      icon: Icons.search,
                      title: 'Mascotas perdidas',
                      subtitle: '${filtered.length} reportes visibles',
                      color: Colors.deepOrange,
                    ),
                    const SizedBox(height: 14),
                    AppSearchField(
                      controller: _search,
                      hint: 'Buscar por nombre, especie, ubicación o contacto',
                      onChanged: (value) => setState(() => _query = value),
                    ),
                    const SizedBox(height: 12),
                    AppFilterChips(
                      options: _speciesOptions(reportes),
                      selected: _species,
                      onSelected: (value) => setState(() => _species = value),
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      const AppEmptyState(
                        icon: Icons.search_off,
                        title: 'Sin reportes',
                        message: 'No se encontraron mascotas perdidas con este filtro.',
                      )
                    else
                      for (final raw in filtered)
                        Builder(
                          builder: (_) {
                            final item = Map<String, dynamic>.from(raw);
                            final estado = _texto(item['estado_reporte'] ?? item['estado']);
                            final color = _estadoColor(estado);
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: color.withOpacity(0.16),
                                  child: Icon(Icons.pets, color: color),
                                ),
                                title: Text(_texto(item['nombre_mascota'])),
                                subtitle: Text(
                                  '${_texto(item['especie'])} · ${_texto(item['direccion_perdida'] ?? item['ubicacion'])}\nContacto: ${_texto(item['telefono_contacto'] ?? item['telefono'])}',
                                ),
                                isThreeLine: true,
                                trailing: AppStatusChip(label: estado, color: color),
                                onTap: () => _showDetail(item),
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
