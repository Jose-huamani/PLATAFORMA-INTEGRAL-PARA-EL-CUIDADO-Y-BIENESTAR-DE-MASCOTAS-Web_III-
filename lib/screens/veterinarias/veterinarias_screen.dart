import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import '../veterinarios/veterinarios_screen.dart';
class VeterinariasScreen extends StatefulWidget {
  const VeterinariasScreen({super.key});

  @override
  State<VeterinariasScreen> createState() => _VeterinariasScreenState();
}

class _VeterinariasScreenState extends State<VeterinariasScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarVeterinarias();
  }

  void _cargarVeterinarias() {
    _future = ApiService.get('/veterinarias');
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['veterinarias'] is List) {
      return data['veterinarias'];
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

  bool _atiende24h(dynamic valor) {
    return valor == 1 || valor == true || valor.toString() == '1';
  }

  Future<void> _refrescar() async {
    setState(_cargarVeterinarias);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Veterinarias'),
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

          final veterinarias = _normalizarLista(snapshot.data);

          if (veterinarias.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No hay veterinarias registradas'),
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
                  itemCount: veterinarias.length,
                  itemBuilder: (context, index) {
                final veterinaria = Map<String, dynamic>.from(veterinarias[index]);

                final nombre = _texto(veterinaria['nombre']);
                final descripcion = _texto(veterinaria['descripcion']);
                final telefono = _texto(veterinaria['telefono']);
                final direccion = _texto(veterinaria['direccion']);
                final horario = _texto(veterinaria['horario_atencion']);
                final atiende24h = _atiende24h(veterinaria['atiende_24h']);
                final idVeterinaria = veterinaria['id_veterinaria'];
                    return InkWell(
  borderRadius: BorderRadius.circular(14),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VeterinariosScreen(
          idVeterinaria: int.parse(idVeterinaria.toString()),
          nombreVeterinaria: nombre,
        ),
      ),
    );
  },
  child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: atiende24h
                                  ? Colors.green.withOpacity(0.15)
                                  : Colors.blue.withOpacity(0.15),
                              child: Icon(
                                Icons.local_hospital,
                                color: atiende24h ? Colors.green : Colors.blue,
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
                            if (atiende24h)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  '24h',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Text(
                          descripcion,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
                        ),

                        const Divider(height: 24),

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
          Icon(
            icon,
            size: 18,
            color: Colors.grey,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: Colors.grey.shade800,
                  fontSize: 14,
                ),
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