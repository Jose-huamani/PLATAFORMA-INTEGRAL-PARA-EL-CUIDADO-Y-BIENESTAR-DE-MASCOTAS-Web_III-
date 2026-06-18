import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import 'mis_solicitudes_adopcion_screen.dart';
class AdopcionesScreen extends StatefulWidget {
  const AdopcionesScreen({super.key});

  @override
  State<AdopcionesScreen> createState() => _AdopcionesScreenState();
}

class _AdopcionesScreenState extends State<AdopcionesScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarAdopciones();
  }

  void _cargarAdopciones() {
    _future = ApiService.get('/adopciones');
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['adopciones'] is List) {
      return data['adopciones'];
    }

    if (data is Map && data['mascotas'] is List) {
      return data['mascotas'];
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
    setState(_cargarAdopciones);
  }

  Future<void> _solicitarAdopcion(Map<String, dynamic> adopcion) async {
    final motivoController = TextEditingController();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Solicitar adopción'),
        content: TextField(
          controller: motivoController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Motivo de adopción',
            hintText: 'Explica por qué deseas adoptar esta mascota',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enviar solicitud'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final motivo = motivoController.text.trim();

    if (motivo.length < 5) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El motivo debe tener al menos 5 caracteres'),
        ),
      );
      return;
    }

    try {
      final idMascotaAdopcion = adopcion['id_mascota_adopcion'];

      await ApiService.post(
        '/solicitudes-adopcion',
        {
          'id_mascota_adopcion': idMascotaAdopcion,
          'motivo': motivo,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud enviada correctamente'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Color _estadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'disponible':
        return Colors.green;
      case 'en proceso':
        return Colors.orange;
      case 'adoptado':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  title: const Text('Adopciones'),
  actions: [
    IconButton(
      tooltip: 'Mis solicitudes',
      icon: const Icon(Icons.assignment),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MisSolicitudesAdopcionScreen(),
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

          final adopciones = _normalizarLista(snapshot.data);

          if (adopciones.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No hay mascotas en adopción'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: adopciones.length,
              itemBuilder: (context, index) {
                final adopcion = Map<String, dynamic>.from(adopciones[index]);

                final nombre = _texto(adopcion['nombre']);
                final especie = _texto(adopcion['especie']);
                final raza = _texto(adopcion['raza']);
                final sexo = _texto(adopcion['sexo']);
                final edad = _texto(adopcion['edad']);
                final color = _texto(adopcion['color']);
                final descripcion = _texto(adopcion['descripcion']);
                final estado = _texto(adopcion['estado']);
                final refugio = _texto(
                  adopcion['nombre_refugio'] ?? adopcion['refugio'],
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
                                Icons.pets,
                                color: colorEstado,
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
                          icon: Icons.category,
                          label: 'Especie',
                          value: especie,
                        ),
                        _InfoLine(
                          icon: Icons.badge,
                          label: 'Raza',
                          value: raza,
                        ),
                        _InfoLine(
                          icon: Icons.wc,
                          label: 'Sexo',
                          value: sexo,
                        ),
                        _InfoLine(
                          icon: Icons.cake,
                          label: 'Edad',
                          value: edad,
                        ),
                        _InfoLine(
                          icon: Icons.color_lens,
                          label: 'Color',
                          value: color,
                        ),
                        _InfoLine(
                          icon: Icons.home_work,
                          label: 'Refugio',
                          value: refugio,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          descripcion,
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                        ),

                        if (estado.toLowerCase() == 'disponible') ...[
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _solicitarAdopcion(adopcion),
                              icon: const Icon(Icons.favorite),
                              label: const Text('Solicitar adopción'),
                            ),
                          ),
                        ],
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
          Icon(
            icon,
            size: 18,
            color: Colors.grey,
          ),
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