import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import 'reserva_peluqueria_form_screen.dart';
import '../../utils/access_guard.dart';

class ServiciosPeluqueriaScreen extends StatefulWidget {
  final int idPeluqueria;
  final String nombrePeluqueria;

  const ServiciosPeluqueriaScreen({
    super.key,
    required this.idPeluqueria,
    required this.nombrePeluqueria,
  });

  @override
  State<ServiciosPeluqueriaScreen> createState() =>
      _ServiciosPeluqueriaScreenState();
}

class _ServiciosPeluqueriaScreenState extends State<ServiciosPeluqueriaScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarServicios();
  }

  void _cargarServicios() {
    _future = ApiService.get(
      '/servicios-peluqueria/centro/${widget.idPeluqueria}',
    );
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['servicios'] is List) {
      return data['servicios'];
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
    setState(_cargarServicios);
  }

  void _abrirReserva(Map<String, dynamic> servicio) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReservaPeluqueriaFormScreen(
          idPeluqueria: widget.idPeluqueria,
          nombrePeluqueria: widget.nombrePeluqueria,
          servicio: servicio,
        ),
      ),
    );
  }

  void _mostrarDetalle(Map<String, dynamic> servicio) {
    final nombre = _texto(servicio['nombre']);
    final descripcion = _texto(servicio['descripcion']);
    final precio = _precio(servicio['precio']);
    final duracion = _texto(servicio['duracion_minutos']);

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
                      backgroundColor: Colors.pink.withOpacity(0.15),
                      child: const Icon(
                        Icons.spa,
                        color: Colors.pink,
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
                  icon: Icons.attach_money,
                  label: 'Precio',
                  value: 'Bs. $precio',
                ),
                _InfoLine(
                  icon: Icons.timer,
                  label: 'Duración',
                  value: '$duracion minutos',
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
                      _abrirReserva(servicio);
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('Reservar servicio'),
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
        title: Text(widget.nombrePeluqueria),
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

          final servicios = _normalizarLista(snapshot.data);

          if (servicios.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No hay servicios registrados'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: servicios.length,
              itemBuilder: (context, index) {
                final servicio = Map<String, dynamic>.from(servicios[index]);

                final nombre = _texto(servicio['nombre']);
                final descripcion = _texto(servicio['descripcion']);
                final precio = _precio(servicio['precio']);
                final duracion = _texto(servicio['duracion_minutos']);

                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _mostrarDetalle(servicio),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.pink.withOpacity(0.15),
                                child: const Icon(
                                  Icons.spa,
                                  color: Colors.pink,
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
                                  'Bs. $precio',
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
                            icon: Icons.timer,
                            label: 'Duración',
                            value: '$duracion minutos',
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