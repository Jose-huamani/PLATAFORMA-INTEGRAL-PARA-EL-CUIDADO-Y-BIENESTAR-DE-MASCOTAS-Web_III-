import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';
import 'evento_detalle_screen.dart';
class EventosScreen extends StatefulWidget {
  const EventosScreen({super.key});

  @override
  State<EventosScreen> createState() =>
      _EventosScreenState();
}

class _EventosScreenState
    extends State<EventosScreen> {

  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _future = ApiService.get('/eventos');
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

  IconData icono(String tipo) {

    switch (tipo) {

      case 'Feria de adopción':
        return Icons.pets;

      case 'Campaña de vacunación':
        return Icons.vaccines;

      case 'Concurso':
        return Icons.emoji_events;

      case 'Evento deportivo':
        return Icons.sports;

      default:
        return Icons.event;
    }
  }

  Color color(String tipo) {

    switch (tipo) {

      case 'Feria de adopción':
        return Colors.green;

      case 'Campaña de vacunación':
        return Colors.blue;

      case 'Concurso':
        return Colors.orange;

      case 'Evento deportivo':
        return Colors.purple;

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

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Eventos',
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

          final eventos =
              _normalizar(
                  snapshot.data);

          if (eventos.isEmpty) {

            return const Center(
              child: Text(
                'No hay eventos disponibles',
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(12),
            itemCount:
                eventos.length,
            itemBuilder:
                (context, index) {

              final evento =
                  Map<String,
                      dynamic>.from(
                eventos[index],
              );

              final tipo =
                  evento[
                          'tipo_evento'] ??
                      'Otro';

return Card(
  child: ListTile(

    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EventoDetalleScreen(
            idEvento: evento['id_evento'],
          ),
        ),
      );
    },

    leading: CircleAvatar(
      backgroundColor:
          color(tipo).withOpacity(0.15),
      child: Icon(
        icono(tipo),
        color: color(tipo),
      ),
    ),

    title: Text(
      evento['titulo'] ?? '',
    ),

    subtitle: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        Text(tipo),

        Text(
          fechaBonita(
            evento['fecha'].toString(),
          ),
        ),

        if (evento['ubicacion'] != null)
          Text(
            evento['ubicacion'],
          ),
      ],
    ),
  ),
);
            },
          );
        },
      ),
    );
  }
}