import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class MisReservasHotelScreen extends StatefulWidget {
  const MisReservasHotelScreen({super.key});

  @override
  State<MisReservasHotelScreen> createState() => _MisReservasHotelScreenState();
}

class _MisReservasHotelScreenState extends State<MisReservasHotelScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarReservas();
  }

  void _cargarReservas() {
    _future = ApiService.get('/reservas-hotel/mis-reservas');
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['reservas'] is List) {
      return data['reservas'];
    }

    if (data is Map && data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  String _texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    final texto = valor.toString();
    return texto.trim().isEmpty ? 'No registrado' : texto;
  }

  String _precio(dynamic valor) {
    if (valor == null) return '0.00';
    final numero = double.tryParse(valor.toString()) ?? 0;
    return numero.toStringAsFixed(2);
  }

  Color _estadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'confirmada':
      case 'confirmado':
        return Colors.green;
      case 'finalizada':
      case 'finalizado':
        return Colors.blue;
      case 'cancelada':
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _cancelarReserva(Map<String, dynamic> reserva) async {
    final idReserva = reserva['id_reserva_hotel'];

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar reserva'),
        content: const Text('¿Seguro que deseas cancelar esta reserva de hotel?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await ApiService.put(
        '/reservas-hotel/$idReserva/cancelar',
        {},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reserva cancelada correctamente'),
        ),
      );

      setState(_cargarReservas);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _refrescar() async {
    setState(_cargarReservas);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis reservas de hotel'),
      ),
      body: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
            );
          }

          final reservas = _normalizarLista(snapshot.data);

          if (reservas.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No tienes reservas de hotel'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: reservas.length,
                  itemBuilder: (context, index) {
                final reserva = Map<String, dynamic>.from(reservas[index]);

                final hotel = _texto(
                  reserva['nombre_hotel'] ?? reserva['hotel'],
                );

                final mascota = _texto(
                  reserva['nombre_mascota'] ?? reserva['mascota'],
                );

                final fechaInicio = _texto(reserva['fecha_inicio']);
                final fechaFin = _texto(reserva['fecha_fin']);
                final observacion = _texto(reserva['observacion']);
                final estado = _texto(reserva['estado']);
                final total = _precio(
                  reserva['total'] ??
                      reserva['monto_total'] ??
                      reserva['precio_total'],
                );

                final colorEstado = _estadoColor(estado);

                    return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colorEstado.withOpacity(0.15),
                              child: Icon(
                                Icons.hotel,
                                color: colorEstado,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                hotel,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: colorEstado.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                estado,
                                style: TextStyle(
                                  color: colorEstado,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        _InfoLine(
                          icon: Icons.pets,
                          label: 'Mascota',
                          value: mascota,
                        ),
                        _InfoLine(
                          icon: Icons.date_range,
                          label: 'Inicio',
                          value: fechaInicio,
                        ),
                        _InfoLine(
                          icon: Icons.event_available,
                          label: 'Fin',
                          value: fechaFin,
                        ),

                        if (total != '0.00')
                          _InfoLine(
                            icon: Icons.attach_money,
                            label: 'Total',
                            value: 'Bs. $total',
                          ),

                        if (observacion != 'No registrado')
                          _InfoLine(
                            icon: Icons.notes,
                            label: 'Observación',
                            value: observacion,
                          ),

                        if (estado.toLowerCase() == 'pendiente' ||
                            estado.toLowerCase() == 'confirmada') ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: () => _cancelarReserva(reserva),
                              icon: const Icon(Icons.cancel),
                              label: const Text('Cancelar reserva'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}