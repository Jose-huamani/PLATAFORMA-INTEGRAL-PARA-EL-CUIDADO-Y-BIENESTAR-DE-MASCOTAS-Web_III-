import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import 'servicios_peluqueria_screen.dart';
import 'mis_reservas_peluqueria_screen.dart';
import '../../utils/access_guard.dart';
class PeluqueriasScreen extends StatefulWidget {
  const PeluqueriasScreen({super.key});

  @override
  State<PeluqueriasScreen> createState() => _PeluqueriasScreenState();
}

class _PeluqueriasScreenState extends State<PeluqueriasScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarPeluquerias();
  }

  void _cargarPeluquerias() {
    _future = ApiService.get('/peluquerias');
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['peluquerias'] is List) {
      return data['peluquerias'];
    }

    if (data is Map && data['centros'] is List) {
      return data['centros'];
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

  Future<void> _refrescar() async {
    setState(_cargarPeluquerias);
  }

  void _abrirServicios(Map<String, dynamic> peluqueria) {
    final idPeluqueria = int.parse(peluqueria['id_peluqueria'].toString());
    final nombre = _texto(peluqueria['nombre']);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiciosPeluqueriaScreen(
          idPeluqueria: idPeluqueria,
          nombrePeluqueria: nombre,
        ),
      ),
    );
  }

  void _mostrarDetalle(Map<String, dynamic> peluqueria) {
    final nombre = _texto(peluqueria['nombre']);
    final descripcion = _texto(peluqueria['descripcion']);
    final telefono = _texto(peluqueria['telefono']);
    final direccion = _texto(peluqueria['direccion']);
    final horario = _texto(peluqueria['horario_atencion']);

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
                        Icons.content_cut,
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
                    onPressed: () {
                      Navigator.pop(context);
                      _abrirServicios(peluqueria);
                    },
                    icon: const Icon(Icons.spa),
                    label: const Text('Ver servicios'),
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
  title: const Text('Baño y peluquería'),
  actions: [
    IconButton(
      tooltip: 'Mis reservas',
      icon: const Icon(Icons.book_online),
      onPressed: () async {
        if (!await AccessGuard.requireOwner(context)) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MisReservasPeluqueriaScreen(),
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

          final peluquerias = _normalizarLista(snapshot.data);

          if (peluquerias.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No hay centros de peluquería registrados'),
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
                  itemCount: peluquerias.length,
                  itemBuilder: (context, index) {
                final peluqueria = Map<String, dynamic>.from(
                  peluquerias[index],
                );

                final nombre = _texto(peluqueria['nombre']);
                final descripcion = _texto(peluqueria['descripcion']);
                final telefono = _texto(peluqueria['telefono']);
                final direccion = _texto(peluqueria['direccion']);
                final horario = _texto(peluqueria['horario_atencion']);

                    return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _mostrarDetalle(peluqueria),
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
                                  Icons.content_cut,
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
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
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
                            icon: Icons.access_time,
                            label: 'Horario',
                            value: horario,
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