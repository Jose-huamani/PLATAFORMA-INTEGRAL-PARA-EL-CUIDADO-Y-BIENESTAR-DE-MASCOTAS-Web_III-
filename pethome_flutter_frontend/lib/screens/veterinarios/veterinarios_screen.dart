import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import '../citas/cita_form_screen.dart';
class VeterinariosScreen extends StatefulWidget {
  final int idVeterinaria;
  final String nombreVeterinaria;

  const VeterinariosScreen({
    super.key,
    required this.idVeterinaria,
    required this.nombreVeterinaria,
  });

  @override
  State<VeterinariosScreen> createState() => _VeterinariosScreenState();
}

class _VeterinariosScreenState extends State<VeterinariosScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarVeterinarios();
  }

  void _cargarVeterinarios() {
    _future = ApiService.get(
      '/veterinarios/veterinaria/${widget.idVeterinaria}',
    );
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['veterinarios'] is List) {
      return data['veterinarios'];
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
    setState(_cargarVeterinarios);
  }

  void _mostrarDetalle(Map<String, dynamic> veterinario) {
    final nombre = _texto(veterinario['nombre']);
    final especialidad = _texto(veterinario['especialidad']);
    final telefono = _texto(veterinario['telefono']);
    final correo = _texto(veterinario['correo']);

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    child: Icon(Icons.person),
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
                icon: Icons.medical_services,
                label: 'Especialidad',
                value: especialidad,
              ),
              _InfoLine(
                icon: Icons.phone,
                label: 'Teléfono',
                value: telefono,
              ),
              _InfoLine(
                icon: Icons.email,
                label: 'Correo',
                value: correo,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child:ElevatedButton.icon(
  onPressed: () {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CitaFormScreen(
          idVeterinaria: widget.idVeterinaria,
          idVeterinario: int.parse(veterinario['id_veterinario'].toString()),
          nombreVeterinaria: widget.nombreVeterinaria,
          nombreVeterinario: nombre,
        ),
      ),
    );
  },
  icon: const Icon(Icons.calendar_month),
  label: const Text('Agendar cita'),
),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nombreVeterinaria),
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

          final veterinarios = _normalizarLista(snapshot.data);

          if (veterinarios.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No hay veterinarios registrados'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: veterinarios.length,
              itemBuilder: (context, index) {
                final veterinario = Map<String, dynamic>.from(
                  veterinarios[index],
                );

                final nombre = _texto(veterinario['nombre']);
                final especialidad = _texto(veterinario['especialidad']);
                final telefono = _texto(veterinario['telefono']);
                final correo = _texto(veterinario['correo']);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal.withOpacity(0.15),
                      child: const Icon(
                        Icons.person,
                        color: Colors.teal,
                      ),
                    ),
                    title: Text(
                      nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Especialidad: $especialidad\nTeléfono: $telefono\nCorreo: $correo',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _mostrarDetalle(veterinario),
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
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Colors.grey),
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