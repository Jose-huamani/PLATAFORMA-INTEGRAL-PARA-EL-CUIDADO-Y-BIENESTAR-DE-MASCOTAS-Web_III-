import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/app_error.dart';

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

  @override
  void initState() {
    super.initState();
    _mascotasFuture = ApiService.get('/mascotas');
  }

  @override
  void dispose() {
    _ubicacionController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['mascotas'] is List) {
      return data['mascotas'];
    }

    if (data is Map && data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  String texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    return valor.toString();
  }

  String fechaFormateada(DateTime fecha) {
    final y = fecha.year.toString().padLeft(4, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');

    return '$y-$m-$d';
  }

  Future<void> seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );

    if (fecha != null) {
      setState(() {
        _fechaPerdida = fecha;
      });
    }
  }

  Future<void> guardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_idMascota == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleccione una mascota'),
        ),
      );
      return;
    }

    if (_fechaPerdida == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleccione una fecha'),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      await ApiService.post(
        '/mascotas-perdidas',
        {
          'id_mascota': _idMascota,
          'ubicacion': _ubicacionController.text.trim(),
          'fecha_perdida': fechaFormateada(_fechaPerdida!),
          'descripcion': _descripcionController.text.trim(),
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reporte publicado correctamente'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva mascota perdida'),
      ),
      body: FutureBuilder(
        future: _mascotasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString(),
            );
          }

          final mascotas = _normalizar(snapshot.data);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  DropdownButtonFormField<int>(
                    value: _idMascota,
                    decoration: const InputDecoration(
                      labelText: 'Mascota',
                      prefixIcon: Icon(Icons.pets),
                    ),
                    items: mascotas.map<DropdownMenuItem<int>>((item) {
                      final mascota =
                          Map<String, dynamic>.from(item);

                      return DropdownMenuItem<int>(
                        value: int.parse(
                          mascota['id_mascota'].toString(),
                        ),
                        child: Text(
                          mascota['nombre'].toString(),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _idMascota = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _ubicacionController,
                    decoration: const InputDecoration(
                      labelText: 'Ubicación',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Ingrese ubicación';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: seleccionarFecha,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      _fechaPerdida == null
                          ? 'Seleccionar fecha'
                          : fechaFormateada(_fechaPerdida!),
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

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed:
                          _guardando ? null : guardar,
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
          );
        },
      ),
    );
  }
}