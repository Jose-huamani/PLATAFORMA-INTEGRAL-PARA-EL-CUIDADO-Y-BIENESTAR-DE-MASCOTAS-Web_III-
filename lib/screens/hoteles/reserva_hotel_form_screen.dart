import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class ReservaHotelFormScreen extends StatefulWidget {
  final Map<String, dynamic> hotel;

  const ReservaHotelFormScreen({
    super.key,
    required this.hotel,
  });

  @override
  State<ReservaHotelFormScreen> createState() => _ReservaHotelFormScreenState();
}

class _ReservaHotelFormScreenState extends State<ReservaHotelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _observacionController = TextEditingController();

  late Future<dynamic> _mascotasFuture;

  int? _idMascota;
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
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

  String _fecha(DateTime fecha) {
    final y = fecha.year.toString().padLeft(4, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _precio(dynamic valor) {
    final numero = double.tryParse(valor.toString()) ?? 0;
    return numero.toStringAsFixed(2);
  }

  int _diasReserva() {
    if (_fechaInicio == null || _fechaFin == null) return 0;
    final dias = _fechaFin!.difference(_fechaInicio!).inDays;
    return dias <= 0 ? 1 : dias;
  }

  Future<void> _seleccionarFechaInicio() async {
    final ahora = DateTime.now();

    final fecha = await showDatePicker(
      context: context,
      initialDate: ahora,
      firstDate: ahora,
      lastDate: DateTime(ahora.year + 2),
    );

    if (fecha != null) {
      setState(() {
        _fechaInicio = fecha;

        if (_fechaFin != null && _fechaFin!.isBefore(fecha)) {
          _fechaFin = null;
        }
      });
    }
  }

  Future<void> _seleccionarFechaFin() async {
    final inicio = _fechaInicio ?? DateTime.now();

    final fecha = await showDatePicker(
      context: context,
      initialDate: inicio.add(const Duration(days: 1)),
      firstDate: inicio.add(const Duration(days: 1)),
      lastDate: DateTime(inicio.year + 2),
    );

    if (fecha != null) {
      setState(() {
        _fechaFin = fecha;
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

    if (_fechaInicio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona la fecha de inicio')),
      );
      return;
    }

    if (_fechaFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona la fecha final')),
      );
      return;
    }

    if (!_fechaFin!.isAfter(_fechaInicio!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La fecha final debe ser posterior a la fecha inicial'),
        ),
      );
      return;
    }

    final idHotel = widget.hotel['id_hotel'];

    setState(() {
      _guardando = true;
    });

    try {
      await ApiService.post(
        '/reservas-hotel',
        {
          'id_mascota': _idMascota,
          'id_hotel': idHotel,
          'fecha_inicio': _fecha(_fechaInicio!),
          'fecha_fin': _fecha(_fechaFin!),
          'observacion': _observacionController.text.trim(),
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reserva realizada correctamente'),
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
    final nombreHotel = _texto(widget.hotel['nombre']);
    final precioDia = double.tryParse(widget.hotel['precio_por_dia'].toString()) ?? 0;
    final total = precioDia * _diasReserva();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservar hotel'),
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
                  'No tienes mascotas registradas. Primero registra una mascota para reservar hotel.',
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
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple.withOpacity(0.15),
                          child: const Icon(
                            Icons.hotel,
                            color: Colors.purple,
                          ),
                        ),
                        title: Text(
                          nombreHotel,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Precio por día: Bs. ${_precio(widget.hotel['precio_por_dia'])}',
                        ),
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
                          onPressed: _guardando ? null : _seleccionarFechaInicio,
                          icon: const Icon(Icons.date_range),
                          label: Text(
                            _fechaInicio == null
                                ? 'Fecha inicio'
                                : _fecha(_fechaInicio!),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _guardando ? null : _seleccionarFechaFin,
                          icon: const Icon(Icons.event_available),
                          label: Text(
                            _fechaFin == null
                                ? 'Fecha fin'
                                : _fecha(_fechaFin!),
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
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Días de reserva'),
                              Text(
                                '${_diasReserva()}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total estimado',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Bs. ${total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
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