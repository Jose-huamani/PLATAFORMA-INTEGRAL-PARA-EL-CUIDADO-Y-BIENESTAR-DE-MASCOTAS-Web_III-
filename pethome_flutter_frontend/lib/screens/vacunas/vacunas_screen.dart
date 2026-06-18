import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';

class VacunasScreen extends StatefulWidget {
  final int idMascota;

  const VacunasScreen({
    super.key,
    required this.idMascota,
  });

  @override
  State<VacunasScreen> createState() =>
      _VacunasScreenState();
}

class _VacunasScreenState
    extends State<VacunasScreen> {

  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();

    _future = ApiService.get(
      '/vacunas/mascota/${widget.idMascota}',
    );
  }

  List normalizar(dynamic data) {

    if (data is List) {
      return data;
    }

    if (data is Map &&
        data['data'] is List) {
      return data['data'];
    }

    return [];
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

  bool proximaPronto(String fecha) {

    try {

      final d =
          DateTime.parse(fecha);

      final hoy =
          DateTime.now();

      return d.difference(hoy)
              .inDays <
          30;

    } catch (_) {

      return false;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Vacunas'),
      ),
      body: FutureBuilder(
        future: _future,
        builder:
            (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message:
                  snapshot.error
                      .toString(),
            );
          }

          final vacunas =
              normalizar(
            snapshot.data,
          );

          if (vacunas.isEmpty) {

            return const Center(
              child: Text(
                'No existen vacunas',
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(
                    12),
            itemCount:
                vacunas.length,
            itemBuilder:
                (context, index) {

              final v =
                  Map<String,
                      dynamic>.from(
                vacunas[index],
              );

              final alerta =
                  proximaPronto(
                v['proxima_dosis'],
              );

              return Card(
                child: ListTile(

                  leading:
                      CircleAvatar(
                    backgroundColor:
                        alerta
                            ? Colors
                                .orange
                                .withOpacity(
                                    0.15)
                            : Colors
                                .green
                                .withOpacity(
                                    0.15),

                    child: Icon(
                      Icons.vaccines,

                      color: alerta
                          ? Colors
                              .orange
                          : Colors
                              .green,
                    ),
                  ),

                  title: Text(
                    v['nombre_vacuna'],
                  ),

                  subtitle: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      Text(
                        'Aplicada: ${fechaBonita(v['fecha_aplicacion'])}',
                      ),

                      Text(
                        'Próxima: ${fechaBonita(v['proxima_dosis'])}',
                      ),

                      Text(
                        'Veterinario: ${v['veterinario']}',
                      ),

                      Text(
                        'Veterinaria: ${v['veterinaria']}',
                      ),
                    ],
                  ),

                  trailing: alerta
                      ? const Icon(
                          Icons.warning,
                          color:
                              Colors.orange,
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