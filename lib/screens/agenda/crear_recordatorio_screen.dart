import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class CrearRecordatorioScreen extends StatefulWidget {
  const CrearRecordatorioScreen({super.key});

  @override
  State<CrearRecordatorioScreen> createState() =>
      _CrearRecordatorioScreenState();
}

class _CrearRecordatorioScreenState
    extends State<CrearRecordatorioScreen> {

  final _formKey = GlobalKey<FormState>();

  int? mascotaSeleccionada;

  final tituloController =
      TextEditingController();

  DateTime? fechaSeleccionada;

  TimeOfDay? horaSeleccionada;

  String tipoSeleccionado = 'Vacuna';

  bool guardando = false;

  List mascotas = [];

  @override
  void initState() {
    super.initState();
    cargarMascotas();
  }

  Future<void> cargarMascotas() async {

    final data =
        await ApiService.get('/mascotas');

    setState(() {
      mascotas = data;
    });
  }

  String fechaFormato(DateTime fecha) {

    return
        "${fecha.year}-"
        "${fecha.month.toString().padLeft(2, '0')}-"
        "${fecha.day.toString().padLeft(2, '0')}";
  }

  String horaFormato(TimeOfDay hora) {

    return
        "${hora.hour.toString().padLeft(2, '0')}:"
        "${hora.minute.toString().padLeft(2, '0')}";
  }

  Future<void> guardar() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (mascotaSeleccionada == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Seleccione una mascota',
          ),
        ),
      );
      return;
    }

    if (fechaSeleccionada == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Seleccione una fecha',
          ),
        ),
      );
      return;
    }

    setState(() {
      guardando = true;
    });

    try {

      await ApiService.post(
        '/agenda-mascotas',
        {
          "id_mascota":
              mascotaSeleccionada,

          "titulo":
              tituloController.text,

          "fecha":
              fechaFormato(
                fechaSeleccionada!,
              ),

          "hora":
              horaSeleccionada == null
                  ? null
                  : horaFormato(
                      horaSeleccionada!,
                    ),

          "tipo_recordatorio":
              tipoSeleccionado
        },
      );

      if (!mounted) return;

      Navigator.pop(context, true);

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text(e.toString()),
        ),
      );
    }

    setState(() {
      guardando = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nuevo Recordatorio',
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        child: Icon(Icons.event_note, size: 32),
                      ),
                      const SizedBox(height: 16),

            DropdownButtonFormField<int>(
              value:
                  mascotaSeleccionada,
              decoration:
                  const InputDecoration(
                labelText:
                    'Mascota',
              ),
              items:
                  mascotas.map<
                      DropdownMenuItem<
                          int>>((m) {

                return DropdownMenuItem(
                  value:
                      m['id_mascota'],
                  child: Text(
                    m['nombre'],
                  ),
                );
              }).toList(),
              onChanged: (v) {
                setState(() {
                  mascotaSeleccionada =
                      v;
                });
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller:
                  tituloController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Título',
              ),
              validator: (v) {

                if (v == null ||
                    v.isEmpty) {
                  return 'Ingrese título';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField(
              value:
                  tipoSeleccionado,
              decoration:
                  const InputDecoration(
                labelText: 'Tipo',
              ),
              items: const [

                DropdownMenuItem(
                  value: 'Vacuna',
                  child:
                      Text('Vacuna'),
                ),

                DropdownMenuItem(
                  value: 'Cita',
                  child:
                      Text('Cita'),
                ),

                DropdownMenuItem(
                  value:
                      'Medicamento',
                  child: Text(
                    'Medicamento',
                  ),
                ),

                DropdownMenuItem(
                  value: 'Baño',
                  child:
                      Text('Baño'),
                ),

                DropdownMenuItem(
                  value:
                      'Peluquería',
                  child: Text(
                    'Peluquería',
                  ),
                ),

                DropdownMenuItem(
                  value: 'Otro',
                  child:
                      Text('Otro'),
                ),
              ],
              onChanged: (v) {
                setState(() {
                  tipoSeleccionado =
                      v!;
                });
              },
            ),

            const SizedBox(height: 16),

            Align(
              child: ElevatedButton.icon(
                icon: const Icon(
                  Icons.calendar_month,
                ),
                label: Text(
                  fechaSeleccionada ==
                          null
                      ? 'Seleccionar fecha'
                      : fechaFormato(
                          fechaSeleccionada!,
                        ),
                ),
                onPressed: () async {

                  final fecha =
                      await showDatePicker(
                    context: context,
                    initialDate:
                        DateTime.now(),
                    firstDate:
                        DateTime.now(),
                    lastDate:
                        DateTime(2030),
                  );

                  if (fecha != null) {

                    setState(() {
                      fechaSeleccionada =
                          fecha;
                    });
                  }
                },
              ),
            ),

            const SizedBox(height: 16),

            Align(
              child: ElevatedButton.icon(
                icon: const Icon(
                  Icons.access_time,
                ),
                label: Text(
                  horaSeleccionada ==
                          null
                      ? 'Seleccionar hora'
                      : horaFormato(
                          horaSeleccionada!,
                        ),
                ),
                onPressed: () async {

                  final hora =
                      await showTimePicker(
                    context: context,
                    initialTime:
                        TimeOfDay.now(),
                  );

                  if (hora != null) {

                    setState(() {
                      horaSeleccionada =
                          hora;
                    });
                  }
                },
              ),
            ),

            const SizedBox(height: 30),

            Align(
              child: ElevatedButton.icon(
                onPressed:
                    guardando
                        ? null
                        : guardar,
                icon: const Icon(Icons.save),
                label: Text(
                  guardando
                      ? 'Guardando...'
                      : 'Guardar',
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
      ),
    );
  }
}