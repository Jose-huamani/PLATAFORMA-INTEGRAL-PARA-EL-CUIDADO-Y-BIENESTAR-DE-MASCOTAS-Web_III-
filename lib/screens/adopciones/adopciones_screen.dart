import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/access_guard.dart';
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

  Future<void> _refrescar() async {
    setState(_cargarAdopciones);
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['adopciones'] is List) return data['adopciones'];
    if (data is Map && data['mascotas'] is List) return data['mascotas'];
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  String _texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    final texto = valor.toString();
    return texto.trim().isEmpty ? 'No registrado' : texto;
  }

  Color _estadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'disponible':
        return Colors.green;
      case 'en proceso':
        return Colors.orange;
      case 'adoptada':
      case 'adoptado':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Future<void> _openSolicitudes() async {
    if (!await AccessGuard.requireOwner(context)) return;
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MisSolicitudesAdopcionScreen()),
    );
  }

  Future<void> _solicitarAdopcion(Map<String, dynamic> adopcion) async {
    if (!await AccessGuard.requireOwner(context)) return;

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
        const SnackBar(content: Text('El motivo debe tener al menos 5 caracteres')),
      );
      return;
    }

    try {
      await ApiService.post('/solicitudes-adopcion', {
        'id_mascota_adopcion': adopcion['id_mascota_adopcion'],
        'motivo': motivo,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Solicitud enviada correctamente')),
      );
      _refrescar();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  void _mostrarDetalle(Map<String, dynamic> adopcion) {
    final nombre = _texto(adopcion['nombre']);
    final especie = _texto(adopcion['especie']);
    final raza = _texto(adopcion['raza']);
    final sexo = _texto(adopcion['sexo']);
    final edad = _texto(adopcion['edad']);
    final color = _texto(adopcion['color']);
    final descripcion = _texto(adopcion['descripcion']);
    final estado = _texto(adopcion['estado_adopcion'] ?? adopcion['estado']);
    final refugio = _texto(adopcion['nombre_refugio'] ?? adopcion['refugio']);
    final foto = adopcion['foto']?.toString();
    final colorEstado = _estadoColor(estado);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ImageBox(imageUrl: foto),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          nombre,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _ChipInfo(label: estado, color: colorEstado),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _InfoLine(icon: Icons.category, label: 'Especie', value: especie),
                  _InfoLine(icon: Icons.badge, label: 'Raza', value: raza),
                  _InfoLine(icon: Icons.wc, label: 'Sexo', value: sexo),
                  _InfoLine(icon: Icons.cake, label: 'Edad', value: edad),
                  _InfoLine(icon: Icons.color_lens, label: 'Color', value: color),
                  _InfoLine(icon: Icons.home_work, label: 'Refugio', value: refugio),
                  _InfoLine(
                    icon: Icons.description,
                    label: 'Descripción',
                    value: descripcion,
                  ),
                  if (estado.toLowerCase() == 'disponible') ...[
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _solicitarAdopcion(adopcion);
                      },
                      icon: const Icon(Icons.favorite),
                      label: const Text('Solicitar adopción'),
                    ),
                  ],
                ],
              ),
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
        title: const Text('Adopciones'),
        actions: [
          IconButton(
            tooltip: 'Mis solicitudes',
            icon: const Icon(Icons.assignment),
            onPressed: _openSolicitudes,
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
                  Center(child: Text('No hay mascotas en adopción')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final columns = width >= 980
                        ? 4
                        : width >= 720
                            ? 3
                            : 2;

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: adopciones.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.82,
                      ),
                      itemBuilder: (context, index) {
                        final adopcion = Map<String, dynamic>.from(adopciones[index]);
                        final estado = _texto(
                          adopcion['estado_adopcion'] ?? adopcion['estado'],
                        );
                        final colorEstado = _estadoColor(estado);

                        return _AdoptionCard(
                          adopcion: adopcion,
                          nombre: _texto(adopcion['nombre']),
                          especie: _texto(adopcion['especie']),
                          refugio: _texto(
                            adopcion['nombre_refugio'] ?? adopcion['refugio'],
                          ),
                          descripcion: _texto(adopcion['descripcion']),
                          estado: estado,
                          colorEstado: colorEstado,
                          onTap: () => _mostrarDetalle(adopcion),
                          onRequest: () => _solicitarAdopcion(adopcion),
                        );
                      },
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

class _AdoptionCard extends StatelessWidget {
  final Map<String, dynamic> adopcion;
  final String nombre;
  final String especie;
  final String refugio;
  final String descripcion;
  final String estado;
  final Color colorEstado;
  final VoidCallback onTap;
  final VoidCallback onRequest;

  const _AdoptionCard({
    required this.adopcion,
    required this.nombre,
    required this.especie,
    required this.refugio,
    required this.descripcion,
    required this.estado,
    required this.colorEstado,
    required this.onTap,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    final foto = adopcion['foto']?.toString();
    final disponible = estado.toLowerCase() == 'disponible';

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: _ImageBox(imageUrl: foto),
            ),
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        _ChipInfo(label: estado, color: colorEstado),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$especie · $refugio',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const Spacer(),
                    if (disponible)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: onRequest,
                          icon: const Icon(Icons.favorite),
                          label: const Text('Solicitar'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageBox extends StatelessWidget {
  final String? imageUrl;

  const _ImageBox({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05)),
      child: url == null || url.isEmpty
          ? const Icon(Icons.pets, size: 48, color: Colors.grey)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.pets,
                size: 48,
                color: Colors.grey,
              ),
            ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  final String label;
  final Color color;

  const _ChipInfo({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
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
      padding: const EdgeInsets.only(bottom: 8),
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
                    style: const TextStyle(fontWeight: FontWeight.bold),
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
