import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';

class EmergenciasScreen extends StatefulWidget {
  const EmergenciasScreen({super.key});

  @override
  State<EmergenciasScreen> createState() =>
      _EmergenciasScreenState();
}

class _EmergenciasScreenState
    extends State<EmergenciasScreen> {

  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _future =
        ApiService.get(
      '/emergencias/mis-emergencias',
    );
  }

  List _normalizar(dynamic data) {

    if (data is List) {
      return data;
    }

    if (data is Map &&
        data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  Color colorEstado(String estado) {

    switch (estado) {

      case 'Pendiente':
        return Colors.orange;

      case 'Atendida':
        return Colors.green;

      case 'Cancelada':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  String fechaBonita(String fecha) {

    try {

      final d =
          DateTime.parse(fecha);

      return
          "${d.day}/${d.month}/${d.year}";

    } catch (_) {

      return fecha;
    }
  }

  Future<void> cancelar(
      int id) async {

    await ApiService.put(
      '/emergencias/$id/cancelar',
      {
        "observacion":
            "Cancelada desde app"
      },
    );

    setState(_cargar);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mis Emergencias',
        ),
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
              message:
                  snapshot.error.toString(),
            );
          }

          final emergencias =
              _normalizar(
            snapshot.data,
          );

          if (emergencias.isEmpty) {

            return const Center(
              child: Text(
                'No tienes emergencias',
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(12),
            itemCount:
                emergencias.length,
            itemBuilder:
                (context, index) {

              final e =
                  Map<String,
                      dynamic>.from(
                emergencias[index],
              );

              final estado =
                  e[
                          'estado_emergencia'] ??
                      '';

              return Card(
                child: ListTile(

                  leading:
                      CircleAvatar(
                    backgroundColor:
                        colorEstado(
                          estado,
                        ).withOpacity(
                            0.15),
                    child: Icon(
                      Icons.warning,
                      color:
                          colorEstado(
                        estado,
                      ),
                    ),
                  ),

                  title: Text(
                    e['mascota'] ?? '',
                  ),

                  subtitle: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      Text(
                        e['descripcion'] ??
                            '',
                      ),

                      Text(
                        fechaBonita(
                          e['fecha_emergencia']
                              .toString(),
                        ),
                      ),

                      Text(
                        estado,
                      ),
                    ],
                  ),

                  trailing:
                      estado ==
                              'Pendiente'
                          ? IconButton(
                              icon:
                                  const Icon(
                                Icons.close,
                              ),
                              onPressed:
                                  () =>
                                      cancelar(
                                e['id_emergencia'],
                              ),
                            )
                          : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}