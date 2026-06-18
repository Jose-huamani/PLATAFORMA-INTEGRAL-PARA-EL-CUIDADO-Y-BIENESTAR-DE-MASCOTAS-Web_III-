import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';

class MapaServiciosScreen extends StatefulWidget {
  const MapaServiciosScreen({super.key});

  @override
  State<MapaServiciosScreen> createState() => _MapaServiciosScreenState();
}

class _MapaServiciosScreenState extends State<MapaServiciosScreen> {
  late Future<dynamic> _future;
  final _search = TextEditingController();
  String _query = '';
  String _type = 'Todos';

  @override
  void initState() {
    super.initState();
    _future = ApiService.get('/mapa/servicios');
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

  IconData _icono(String tipo) {
    switch (tipo) {
      case 'Veterinaria':
        return Icons.local_hospital;
      case 'Refugio':
        return Icons.home;
      case 'Hotel':
        return Icons.hotel;
      case 'Peluqueria':
      case 'Peluquería':
        return Icons.content_cut;
      case 'Tienda':
        return Icons.store;
      default:
        return Icons.location_on;
    }
  }

  Color _color(String tipo) {
    switch (tipo) {
      case 'Veterinaria':
        return Colors.red;
      case 'Refugio':
        return Colors.orange;
      case 'Hotel':
        return Colors.brown;
      case 'Peluqueria':
      case 'Peluquería':
        return Colors.pink;
      case 'Tienda':
        return Colors.green;
      default:
        return Colors.blueGrey;
    }
  }

  List<String> _types(List servicios) {
    final values = <String>{'Todos'};
    for (final raw in servicios) {
      final item = Map<String, dynamic>.from(raw);
      final type = item['tipo']?.toString();
      if (type != null && type.isNotEmpty) values.add(type);
    }
    return values.toList();
  }

  List _filtrar(List servicios) {
    final q = _query.trim().toLowerCase();
    return servicios.where((raw) {
      final item = Map<String, dynamic>.from(raw);
      final matchesText = q.isEmpty ||
          item.values.any((value) => value.toString().toLowerCase().contains(q));
      final matchesType = _type == 'Todos' || item['tipo'] == _type;
      return matchesText && matchesType;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de Servicios')),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString());
          }

          final servicios = _normalizar(snapshot.data);
          final filtered = _filtrar(servicios);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppSectionHeader(
                    icon: Icons.map,
                    title: 'Servicios por ubicación',
                    subtitle: 'Vista simulada sin Google Maps real',
                    color: Colors.cyan,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 170,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        colors: [
                          Colors.cyan.withOpacity(0.22),
                          Colors.green.withOpacity(0.12),
                        ],
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.07)),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_on, size: 46),
                          SizedBox(height: 8),
                          Text(
                            'Mapa visual referencial',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('Usa las tarjetas para ubicar servicios disponibles.'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppSearchField(
                    controller: _search,
                    hint: 'Buscar servicio, dirección o teléfono',
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: 12),
                  AppFilterChips(
                    options: _types(servicios),
                    selected: _type,
                    onSelected: (value) => setState(() => _type = value),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    const AppEmptyState(
                      icon: Icons.map_outlined,
                      title: 'Sin servicios',
                      message: 'No se encontraron servicios para este filtro.',
                    )
                  else
                    for (final raw in filtered)
                      Builder(
                        builder: (_) {
                          final s = Map<String, dynamic>.from(raw);
                          final tipo = s['tipo']?.toString() ?? 'Servicio';
                          final color = _color(tipo);
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: color.withOpacity(0.16),
                                child: Icon(_icono(tipo), color: color),
                              ),
                              title: Text(s['nombre']?.toString() ?? 'Servicio'),
                              subtitle: Text(
                                '$tipo\n${s['direccion'] ?? 'Sin dirección'} · ${s['telefono'] ?? 'Sin teléfono'}',
                              ),
                              isThreeLine: true,
                              trailing: AppStatusChip(label: 'Disponible', color: color),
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
