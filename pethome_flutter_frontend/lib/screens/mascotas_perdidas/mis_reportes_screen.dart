import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';

class MisReportesScreen extends StatefulWidget {
  const MisReportesScreen({super.key});

  @override
  State<MisReportesScreen> createState() => _MisReportesScreenState();
}

class _MisReportesScreenState extends State<MisReportesScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _future = ApiService.get('/mascotas-perdidas/mis-reportes');
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['reportes'] is List) {
      return data['reportes'];
    }

    if (data is Map && data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  String texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    return valor.toString();
  }

  Color colorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'encontrado':
        return Colors.green;
      case 'perdido':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Future<void> marcarEncontrado(int id) async {
    try {
      await ApiService.put(
        '/mascotas-perdidas/$id/encontrado',
        {},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mascota marcada como encontrada'),
        ),
      );

      setState(_cargar);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Future<void> eliminar(int id) async {
    try {
      await ApiService.delete(
        '/mascotas-perdidas/$id',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reporte eliminado'),
        ),
      );

      setState(_cargar);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Future<void> refresh() async {
    setState(_cargar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis reportes'),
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

          final reportes =
              _normalizar(snapshot.data);

          if (reportes.isEmpty) {
            return const Center(
              child: Text(
                'No tienes reportes publicados',
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: reportes.length,
              itemBuilder: (context, index) {
                final reporte =
                    Map<String, dynamic>.from(
                  reportes[index],
                );

                final id = int.parse(
                  reporte['id_reporte'].toString(),
                );

                final nombre =
                    texto(reporte['nombre_mascota']);

                final ubicacion =
                    texto(reporte['ubicacion']);

                final fecha =
                    texto(reporte['fecha_perdida']);

                final estado =
                    texto(reporte['estado']);

                return Card(
                  child: Padding(
                    padding:
                        const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                nombre,
                                style:
                                    const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),

                            Chip(
                              label: Text(
                                estado,
                              ),
                              backgroundColor:
                                  colorEstado(
                                    estado,
                                  ).withOpacity(
                                    0.15,
                                  ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Ubicación: $ubicacion',
                        ),

                        Text(
                          'Fecha: $fecha',
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            if (estado
                                    .toLowerCase() ==
                                'perdido')
                              Expanded(
                                child:
                                    ElevatedButton.icon(
                                  onPressed: () =>
                                      marcarEncontrado(
                                          id),
                                  icon: const Icon(
                                    Icons.check,
                                  ),
                                  label: const Text(
                                    'Encontrado',
                                  ),
                                ),
                              ),

                            if (estado
                                    .toLowerCase() ==
                                'perdido')
                              const SizedBox(
                                width: 10,
                              ),

                            Expanded(
                              child:
                                  OutlinedButton.icon(
                                onPressed: () =>
                                    eliminar(id),
                                icon: const Icon(
                                  Icons.delete,
                                ),
                                label: const Text(
                                  'Eliminar',
                                ),
                              ),
                            ),
                          ],
                        ),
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