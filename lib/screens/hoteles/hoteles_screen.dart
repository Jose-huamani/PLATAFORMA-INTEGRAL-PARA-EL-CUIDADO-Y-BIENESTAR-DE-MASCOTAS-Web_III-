import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import 'reserva_hotel_form_screen.dart';
import 'mis_reservas_hotel_screen.dart';
import '../../utils/access_guard.dart';
class HotelesScreen extends StatefulWidget {
  const HotelesScreen({super.key});

  @override
  State<HotelesScreen> createState() => _HotelesScreenState();
}

class _HotelesScreenState extends State<HotelesScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarHoteles();
  }

  void _cargarHoteles() {
    _future = ApiService.get('/hoteles');
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['hoteles'] is List) {
      return data['hoteles'];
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

  Future<void> _refrescar() async {
    setState(_cargarHoteles);
  }

  void _mostrarDetalle(Map<String, dynamic> hotel) {
    final nombre = _texto(hotel['nombre']);
    final descripcion = _texto(hotel['descripcion']);
    final telefono = _texto(hotel['telefono']);
    final direccion = _texto(hotel['direccion']);
    final capacidad = _texto(hotel['capacidad']);
    final precio = _precio(hotel['precio_por_dia']);
    final horario = _texto(hotel['horario_atencion']);

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.purple.withOpacity(0.15),
                      child: const Icon(
                        Icons.hotel,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        nombre,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                _InfoLine(
                  icon: Icons.phone,
                  label: 'Teléfono',
                  value: telefono,
                ),
                _InfoLine(
                  icon: Icons.location_on,
                  label: 'Dirección',
                  value: direccion,
                ),
                _InfoLine(
                  icon: Icons.groups,
                  label: 'Capacidad',
                  value: capacidad,
                ),
                _InfoLine(
                  icon: Icons.attach_money,
                  label: 'Precio por día',
                  value: 'Bs. $precio',
                ),
                _InfoLine(
                  icon: Icons.access_time,
                  label: 'Horario',
                  value: horario,
                ),

                const SizedBox(height: 10),

                Text(
                  descripcion,
                  style: const TextStyle(fontSize: 14),
                ),

                const SizedBox(height: 18),

                Align(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (!await AccessGuard.requireOwner(context)) return;

                      Navigator.pop(context);

                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReservaHotelFormScreen(
                            hotel: hotel,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('Reservar hotel'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  title: const Text('Hotel y guardería'),
  actions: [
    IconButton(
      tooltip: 'Mis reservas',
      icon: const Icon(Icons.book_online),
      onPressed: () async {
        if (!await AccessGuard.requireOwner(context)) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MisReservasHotelScreen(),
          ),
        );
      },
    ),
  ],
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

          final hoteles = _normalizarLista(snapshot.data);

          if (hoteles.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No hay hoteles registrados'),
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
                  itemCount: hoteles.length,
                  itemBuilder: (context, index) {
                final hotel = Map<String, dynamic>.from(hoteles[index]);

                final nombre = _texto(hotel['nombre']);
                final descripcion = _texto(hotel['descripcion']);
                final telefono = _texto(hotel['telefono']);
                final direccion = _texto(hotel['direccion']);
                final capacidad = _texto(hotel['capacidad']);
                final precio = _precio(hotel['precio_por_dia']);

                    return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _mostrarDetalle(hotel),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.purple.withOpacity(0.15),
                                child: const Icon(
                                  Icons.hotel,
                                  color: Colors.purple,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  nombre,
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
                                  color: Colors.green.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Bs. $precio/día',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          _InfoLine(
                            icon: Icons.phone,
                            label: 'Teléfono',
                            value: telefono,
                          ),
                          _InfoLine(
                            icon: Icons.location_on,
                            label: 'Dirección',
                            value: direccion,
                          ),
                          _InfoLine(
                            icon: Icons.groups,
                            label: 'Capacidad',
                            value: capacidad,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            descripcion,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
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