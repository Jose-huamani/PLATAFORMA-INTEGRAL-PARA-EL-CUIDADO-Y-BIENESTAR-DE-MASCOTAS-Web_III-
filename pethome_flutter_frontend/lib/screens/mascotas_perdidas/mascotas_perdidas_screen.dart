import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';
import 'crear_reporte_screen.dart';
import 'mis_reportes_screen.dart';

class MascotasPerdidasScreen extends StatefulWidget {
  const MascotasPerdidasScreen({super.key});

  @override
  State<MascotasPerdidasScreen> createState() =>
      _MascotasPerdidasScreenState();
}

class _MascotasPerdidasScreenState extends State<MascotasPerdidasScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  void _cargarReportes() {
    _future = ApiService.get('/mascotas-perdidas');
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

  Color estadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'perdido':
        return Colors.red;
      case 'encontrado':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  Future<void> _refresh() async {
    setState(_cargarReportes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mascotas Perdidas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MisReportesScreen(),
                ),
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CrearReporteScreen(),
            ),
          );

          setState(_cargarReportes);
        },
        child: const Icon(Icons.add),
      ),

      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString(),
            );
          }

          final reportes = _normalizar(snapshot.data);

          if (reportes.isEmpty) {
            return const Center(
              child: Text(
                'No existen reportes',
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: reportes.length,
              itemBuilder: (context, index) {
                final reporte =
                    Map<String, dynamic>.from(reportes[index]);

                final nombre = texto(reporte['nombre_mascota']);
                final especie = texto(reporte['especie']);
                final ubicacion = texto(reporte['ubicacion']);
                final telefono = texto(reporte['telefono']);
                final fecha = texto(reporte['fecha_perdida']);
                final estado = texto(reporte['estado']);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  estadoColor(estado)
                                      .withOpacity(0.15),
                              child: Icon(
                                Icons.pets,
                                color:
                                    estadoColor(estado),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Text(
                                nombre,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),

                            Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: estadoColor(estado)
                                    .withOpacity(0.15),
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: Text(
                                estado,
                                style: TextStyle(
                                  color:
                                      estadoColor(estado),
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text("Especie: $especie"),
                        Text("Ubicación: $ubicacion"),
                        Text("Fecha: $fecha"),
                        Text("Contacto: $telefono"),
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