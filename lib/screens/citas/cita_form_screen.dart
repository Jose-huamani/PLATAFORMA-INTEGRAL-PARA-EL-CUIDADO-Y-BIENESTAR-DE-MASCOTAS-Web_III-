import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class CitaFormScreen extends StatefulWidget {
  final int idVeterinaria;
  final int idVeterinario;
  final String nombreVeterinaria;
  final String nombreVeterinario;

  const CitaFormScreen({
    super.key,
    required this.idVeterinaria,
    required this.idVeterinario,
    required this.nombreVeterinaria,
    required this.nombreVeterinario,
  });

  @override
  State<CitaFormScreen> createState() => _CitaFormScreenState();
}

class _CitaFormScreenState extends State<CitaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motivoController = TextEditingController();

  late Future<dynamic> _mascotasFuture;

  int? _idMascota;
  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;

  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _mascotasFuture = ApiService.get('/mascotas');
  }

  @override
  void dispose() {
    _motivoController.dispose();
    super.dispose();
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['mascotas'] is List) {
      return data['mascotas'];
    }

    if (data is Map && data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  String _texto(dynamic valor) {
    if (valor == null) return '';
    return valor.toString();
  }

  String _formatearFecha(DateTime fecha) {
    final year = fecha.year.toString().padLeft(4, '0');
    final month = fecha.month.toString().padLeft(2, '0');
    final day = fecha.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  String _formatearHora(TimeOfDay hora) {
    final hour = hora.hour.toString().padLeft(2, '0');
    final minute = hora.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  bool _fechaHoraEnPasado() {
    if (_fechaSeleccionada == null || _horaSeleccionada == null) return false;
    final selected = DateTime(
      _fechaSeleccionada!.year,
      _fechaSeleccionada!.month,
      _fechaSeleccionada!.day,
      _horaSeleccionada!.hour,
      _horaSeleccionada!.minute,
    );
    return selected.isBefore(DateTime.now());
  }

  Future<void> _seleccionarFecha() async {
    final ahora = DateTime.now();

    final fecha = await showDatePicker(
      context: context,
      initialDate: ahora,
      firstDate: ahora,
      lastDate: DateTime(ahora.year + 2),
    );

    if (fecha != null) {
      setState(() {
        _fechaSeleccionada = fecha;
      });
    }
  }

  Future<void> _seleccionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (hora != null) {
      setState(() {
        _horaSeleccionada = hora;
      });
    }
  }

  Future<void> _guardarCita() async {
    if (!_formKey.currentState!.validate()) return;

    if (_idMascota == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una mascota')),
      );
      return;
    }

    if (_fechaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una fecha')),
      );
      return;
    }

    if (_horaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una hora')),
      );
      return;
    }

    if (_fechaHoraEnPasado()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una fecha y hora futura disponible'),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      await ApiService.post(
        '/citas-veterinarias',
        {
          'id_mascota': _idMascota,
          'id_veterinaria': widget.idVeterinaria,
          'id_veterinario': widget.idVeterinario,
          'fecha': _formatearFecha(_fechaSeleccionada!),
          'hora': _formatearHora(_horaSeleccionada!),
          'motivo': _motivoController.text.trim(),
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cita registrada correctamente'),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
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

  InputDecoration _decoracion(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fechaTexto = _fechaSeleccionada == null
        ? 'Seleccionar fecha'
        : _formatearFecha(_fechaSeleccionada!);

    final horaTexto = _horaSeleccionada == null
        ? 'Seleccionar hora'
        : _formatearHora(_horaSeleccionada!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agendar cita'),
      ),
      body: FutureBuilder<dynamic>(
        future: _mascotasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
            );
          }

          final mascotas = _normalizarLista(snapshot.data);

          if (mascotas.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No tienes mascotas registradas. Primero registra una mascota para poder agendar una cita.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                children: [
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.local_hospital),
                            ),
                            title: Text(widget.nombreVeterinaria),
                            subtitle: Text(
                              'Veterinario: ${widget.nombreVeterinario}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<int>(
                    value: _idMascota,
                    decoration: _decoracion('Mascota', Icons.pets),
                    items: mascotas.map<DropdownMenuItem<int>>((item) {
                      final mascota = Map<String, dynamic>.from(item);
                      final id = int.parse(mascota['id_mascota'].toString());
                      final nombre = _texto(mascota['nombre']);
                      final especie = _texto(mascota['especie']);

                      return DropdownMenuItem<int>(
                        value: id,
                        child: Text('$nombre - $especie'),
                      );
                    }).toList(),
                    onChanged: _guardando
                        ? null
                        : (value) {
                            setState(() {
                              _idMascota = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecciona una mascota';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _motivoController,
                    maxLines: 3,
                    decoration: _decoracion('Motivo de la cita', Icons.notes),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El motivo es obligatorio';
                      }

                      if (value.trim().length < 5) {
                        return 'El motivo debe tener al menos 5 caracteres';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _guardando ? null : _seleccionarFecha,
                          icon: const Icon(Icons.calendar_month),
                          label: Text(fechaTexto),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _guardando ? null : _seleccionarHora,
                          icon: const Icon(Icons.access_time),
                          label: Text(horaTexto),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Align(
                    child: ElevatedButton.icon(
                      onPressed: _guardando ? null : _guardarCita,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(
                        _guardando ? 'Guardando...' : 'Confirmar cita',
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                ],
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