import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';

class EventoDetalleScreen extends StatefulWidget {
  final int idEvento;

  const EventoDetalleScreen({
    super.key,
    required this.idEvento,
  });

  @override
  State<EventoDetalleScreen> createState() =>
      _EventoDetalleScreenState();
}

class _EventoDetalleScreenState
    extends State<EventoDetalleScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();

    _future = ApiService.get(
      '/eventos/${widget.idEvento}',
    );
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
      appBar: AppBar(
        title: const Text('Detalle Evento'),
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

          final evento = snapshot.data;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                evento['titulo'] ?? '',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.event),
                title: const Text('Tipo'),
                subtitle: Text(
                  evento['tipo_evento'] ?? '',
                ),
              ),

              ListTile(
                leading:
                    const Icon(Icons.calendar_month),
                title: const Text('Fecha'),
                subtitle: Text(
                  fechaBonita(
                    evento['fecha'].toString(),
                  ),
                ),
              ),

              ListTile(
                leading:
                    const Icon(Icons.access_time),
                title: const Text('Hora'),
                subtitle: Text(
                  evento['hora'] ?? '',
                ),
              ),

              ListTile(
                leading:
                    const Icon(Icons.location_on),
                title: const Text('Ubicación'),
                subtitle: Text(
                  evento['ubicacion'] ??
                      'No registrada',
                ),
              ),

              ListTile(
                leading:
                    const Icon(Icons.person),
                title: const Text('Organizador'),
                subtitle: Text(
                  evento['organizador'] ?? '',
                ),
              ),

              ListTile(
                leading:
                    const Icon(Icons.group),
                title: const Text('Cupos'),
                subtitle: Text(
                  evento['cupos']?.toString() ??
                      'Sin límite',
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Descripción',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                evento['descripcion'] ??
                    'Sin descripción',
              ),
            ],
          );
        },
      ),
    );
  }
}