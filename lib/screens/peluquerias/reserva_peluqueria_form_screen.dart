import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class ReservaPeluqueriaFormScreen extends StatefulWidget {
  final int idPeluqueria;
  final String nombrePeluqueria;
  final Map<String, dynamic> servicio;

  const ReservaPeluqueriaFormScreen({
    super.key,
    required this.idPeluqueria,
    required this.nombrePeluqueria,
    required this.servicio,
  });

  @override
  State<ReservaPeluqueriaFormScreen> createState() =>
      _ReservaPeluqueriaFormScreenState();
}

class _ReservaPeluqueriaFormScreenState
    extends State<ReservaPeluqueriaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _observacionController = TextEditingController();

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
    _observacionController.dispose();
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
    if (valor == null) return 'No registrado';
    final texto = valor.toString();
    return texto.trim().isEmpty ? 'No registrado' : texto;
  }

  String _precio(dynamic valor) {
    final numero = double.tryParse(valor.toString()) ?? 0;
    return numero.toStringAsFixed(2);
  }

  String _fecha(DateTime fecha) {
    final y = fecha.year.toString().padLeft(4, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _hora(TimeOfDay hora) {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    return '$h:$m';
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

  Future<void> _crearReserva() async {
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
        '/reservas-peluqueria',
        {
          'id_mascota': _idMascota,
          'id_peluqueria': widget.idPeluqueria,
          'id_servicio_peluqueria': widget.servicio['id_servicio_peluqueria'],
          'fecha': _fecha(_fechaSeleccionada!),
          'hora': _hora(_horaSeleccionada!),
          'observacion': _observacionController.text.trim(),
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reserva registrada correctamente'),
        ),
      );

      Navigator.pop(context, true);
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombreServicio = _texto(widget.servicio['nombre']);
    final precio = _precio(widget.servicio['precio']);
    final duracion = _texto(widget.servicio['duracion_minutos']);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservar peluquería'),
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
                  'No tienes mascotas registradas. Primero registra una mascota para reservar un servicio.',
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
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.pink.withOpacity(0.15),
                              child: const Icon(
                                Icons.spa,
                                color: Colors.pink,
                              ),
                            ),
                            title: Text(
                              nombreServicio,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${widget.nombrePeluqueria}\nBs. $precio - $duracion minutos',
                            ),
                            isThreeLine: true,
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

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _guardando ? null : _seleccionarFecha,
                          icon: const Icon(Icons.calendar_month),
                          label: Text(
                            _fechaSeleccionada == null
                                ? 'Fecha'
                                : _fecha(_fechaSeleccionada!),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _guardando ? null : _seleccionarHora,
                          icon: const Icon(Icons.access_time),
                          label: Text(
                            _horaSeleccionada == null
                                ? 'Hora'
                                : _hora(_horaSeleccionada!),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _observacionController,
                    maxLines: 3,
                    decoration: _decoracion(
                      'Observación',
                      Icons.notes,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total estimado',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Bs. $precio',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Align(
                    child: ElevatedButton.icon(
                      onPressed: _guardando ? null : _crearReserva,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(
                        _guardando ? 'Guardando...' : 'Confirmar reserva',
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