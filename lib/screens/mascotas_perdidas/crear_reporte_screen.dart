import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class CrearReporteScreen extends StatefulWidget {
  const CrearReporteScreen({super.key});

  @override
  State<CrearReporteScreen> createState() => _CrearReporteScreenState();
}

class _CrearReporteScreenState extends State<CrearReporteScreen> {
  final _formKey = GlobalKey<FormState>();
  late Future<dynamic> _mascotasFuture;

  int? _idMascota;
  DateTime? _fechaPerdida;
  bool _guardando = false;

  final _ubicacionController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _nombreDuenoController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _correoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mascotasFuture = ApiService.get('/mascotas');
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    final user = await StorageService.getUser();
    if (!mounted) return;
    _nombreDuenoController.text = user['nombre'] ?? '';
    _correoController.text = user['correo'] ?? '';
  }

  @override
  void dispose() {
    _ubicacionController.dispose();
    _descripcionController.dispose();
    _nombreDuenoController.dispose();
    _telefonoController.dispose();
    _correoController.dispose();
    super.dispose();
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['mascotas'] is List) return data['mascotas'];
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  Map<String, dynamic>? _mascotaSeleccionada(List mascotas) {
    if (_idMascota == null) return null;
    for (final item in mascotas) {
      final mascota = Map<String, dynamic>.from(item);
      if (mascota['id_mascota'].toString() == _idMascota.toString()) {
        return mascota;
      }
    }
    return null;
  }

  String _texto(dynamic valor) {
    if (valor == null) return '';
    return valor.toString().trim();
  }

  String _fechaFormateada(DateTime fecha) {
    final y = fecha.year.toString().padLeft(4, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );

    if (fecha != null) {
      setState(() => _fechaPerdida = fecha);
    }
  }

  Future<void> _guardar(List mascotas) async {
    if (!_formKey.currentState!.validate()) return;

    final mascota = _mascotaSeleccionada(mascotas);
    if (mascota == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione una mascota')),
      );
      return;
    }

    if (_fechaPerdida == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione una fecha')),
      );
      return;
    }

    setState(() => _guardando = true);

    final body = <String, dynamic>{
      'id_mascota': _idMascota,
      'nombre_mascota': _texto(mascota['nombre']),
      'especie': _texto(mascota['especie']),
      'descripcion': _descripcionController.text.trim(),
      'nombre_dueno': _nombreDuenoController.text.trim(),
      'telefono_contacto': _telefonoController.text.trim(),
      'fecha_perdida': _fechaFormateada(_fechaPerdida!),
      'direccion_perdida': _ubicacionController.text.trim(),
    };

    for (final key in ['raza', 'sexo', 'color']) {
      final value = _texto(mascota[key]);
      if (value.isNotEmpty) body[key] = value;
    }

    final correo = _correoController.text.trim();
    if (correo.isNotEmpty) body['correo_contacto'] = correo;

    final foto = _texto(mascota['foto_principal']);
    if (foto.isNotEmpty) body['foto'] = foto;

    try {
      await ApiService.post('/mascotas-perdidas', body);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reporte publicado correctamente')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String? _obligatorio(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva mascota perdida')),
      body: FutureBuilder(
        future: _mascotasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString());
          }

          final mascotas = _normalizar(snapshot.data);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 32,
                            child: Icon(Icons.search, size: 32),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            value: _idMascota,
                            decoration: const InputDecoration(
                              labelText: 'Mascota',
                              prefixIcon: Icon(Icons.pets),
                            ),
                            items: mascotas.map<DropdownMenuItem<int>>((item) {
                              final mascota = Map<String, dynamic>.from(item);
                              return DropdownMenuItem<int>(
                                value: int.parse(mascota['id_mascota'].toString()),
                                child: Text(mascota['nombre'].toString()),
                              );
                            }).toList(),
                            onChanged: (value) => setState(() => _idMascota = value),
                            validator: (value) =>
                                value == null ? 'Seleccione una mascota' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nombreDuenoController,
                            decoration: const InputDecoration(
                              labelText: 'Nombre del dueño',
                              prefixIcon: Icon(Icons.person),
                            ),
                            validator: _obligatorio,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _telefonoController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Teléfono de contacto',
                              prefixIcon: Icon(Icons.phone),
                            ),
                            validator: _obligatorio,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _correoController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Correo de contacto opcional',
                              prefixIcon: Icon(Icons.email),
                            ),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isNotEmpty && !text.contains('@')) {
                                return 'Correo inválido';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _ubicacionController,
                            decoration: const InputDecoration(
                              labelText: 'Ubicación donde se perdió',
                              prefixIcon: Icon(Icons.location_on),
                            ),
                            validator: _obligatorio,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _seleccionarFecha,
                            icon: const Icon(Icons.calendar_month),
                            label: Text(
                              _fechaPerdida == null
                                  ? 'Seleccionar fecha'
                                  : _fechaFormateada(_fechaPerdida!),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _descripcionController,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Descripción',
                              prefixIcon: Icon(Icons.description),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Align(
                            child: ElevatedButton.icon(
                              onPressed:
                                  _guardando ? null : () => _guardar(mascotas),
                              icon: const Icon(Icons.save),
                              label: Text(
                                _guardando
                                    ? 'Guardando...'
                                    : 'Publicar reporte',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
