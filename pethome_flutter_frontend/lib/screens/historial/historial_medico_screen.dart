import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';

class HistorialMedicoScreen extends StatefulWidget {
  final int idMascota;

  const HistorialMedicoScreen({
    super.key,
    required this.idMascota,
  });

  @override
  State<HistorialMedicoScreen> createState() =>
      _HistorialMedicoScreenState();
}

class _HistorialMedicoScreenState
    extends State<HistorialMedicoScreen> {

  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();

    _future = ApiService.get(
      '/historial-medico/mascota/${widget.idMascota}',
    );
  }

  List normalizar(dynamic data) {

    if (data is List) return data;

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

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Historial Médico',
        ),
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
                  snapshot.error.toString(),
            );
          }

          final historial =
              normalizar(
            snapshot.data,
          );

          if (historial.isEmpty) {

            return const Center(
              child: Text(
                'No existe historial médico',
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(12),
            itemCount:
                historial.length,
            itemBuilder:
                (context, index) {

              final h =
                  Map<String,
                      dynamic>.from(
                historial[index],
              );

              return Card(
                child: ExpansionTile(

                  leading:
                      const CircleAvatar(
                    child: Icon(
                      Icons.medical_services,
                    ),
                  ),

                  title: Text(
                    fechaBonita(
                      h['fecha_consulta'],
                    ),
                  ),

                  subtitle: Text(
                    h['veterinario'] ??
                        '',
                  ),

                  children: [

                    ListTile(
                      title:
                          const Text(
                        'Diagnóstico',
                      ),
                      subtitle: Text(
                        h['diagnostico'] ??
                            '',
                      ),
                    ),

                    ListTile(
                      title:
                          const Text(
                        'Tratamiento',
                      ),
                      subtitle: Text(
                        h['tratamiento'] ??
                            '',
                      ),
                    ),

                    ListTile(
                      title:
                          const Text(
                        'Receta',
                      ),
                      subtitle: Text(
                        h['receta'] ??
                            '',
                      ),
                    ),

                    ListTile(
                      title:
                          const Text(
                        'Observaciones',
                      ),
                      subtitle: Text(
                        h['observaciones'] ??
                            '',
                      ),
                    ),

                    ListTile(
                      title:
                          const Text(
                        'Veterinaria',
                      ),
                      subtitle: Text(
                        h['veterinaria'] ??
                            '',
                      ),
                    ),

                    ListTile(
                      title:
                          const Text(
                        'Especialidad',
                      ),
                      subtitle: Text(
                        h['especialidad'] ??
                            '',
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}