import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class BusinessField {
  final String name;
  final String label;
  final IconData icon;
  final bool required;
  final bool multiline;
  final bool isNumber;
  final bool isBool;

  const BusinessField({
    required this.name,
    required this.label,
    required this.icon,
    this.required = false,
    this.multiline = false,
    this.isNumber = false,
    this.isBool = false,
  });
}

class BusinessProfileScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final String getPath;
  final String createPath;
  final String updatePath;
  final IconData icon;
  final Color color;
  final List<BusinessField> fields;

  const BusinessProfileScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.getPath,
    required this.createPath,
    required this.updatePath,
    required this.icon,
    required this.color,
    required this.fields,
  });

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _boolValues = {};
  late Future<void> _future;
  bool _saving = false;
  bool _exists = false;

  @override
  void initState() {
    super.initState();
    for (final field in widget.fields) {
      if (field.isBool) {
        _boolValues[field.name] = false;
      } else {
        _controllers[field.name] = TextEditingController();
      }
    }
    _future = _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.get(widget.getPath);
      if (data is Map) {
        _exists = true;
        final item = Map<String, dynamic>.from(data);
        for (final field in widget.fields) {
          final value = item[field.name];
          if (field.isBool) {
            _boolValues[field.name] = value == 1 || value == true;
          } else {
            _controllers[field.name]?.text = value?.toString() ?? '';
          }
        }
      }
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      if (message.toLowerCase().contains('no tienes') ||
          message.toLowerCase().contains('no encontrado')) {
        _exists = false;
        return;
      }
      rethrow;
    }
  }

  Future<void> _reload() async {
    setState(() {
      _future = _load();
    });
  }

  dynamic _fieldValue(BusinessField field) {
    if (field.isBool) {
      return (_boolValues[field.name] ?? false) ? 1 : 0;
    }

    final value = _controllers[field.name]?.text.trim() ?? '';
    if (value.isEmpty) return null;

    if (field.isNumber) {
      return num.tryParse(value) ?? value;
    }

    return value;
  }

  String? _validateField(BusinessField field, String? value) {
    final text = value?.trim() ?? '';
    if (field.required && text.isEmpty) {
      return 'Campo obligatorio';
    }
    if (text.isEmpty) return null;

    if (field.isNumber) {
      final number = num.tryParse(text);
      if (number == null) return 'Ingresa un número válido';

      if (field.name == 'latitud' && (number < -90 || number > 90)) {
        return 'La latitud debe estar entre -90 y 90';
      }
      if (field.name == 'longitud' && (number < -180 || number > 180)) {
        return 'La longitud debe estar entre -180 y 180';
      }
      if ((field.name == 'precio' ||
              field.name == 'precio_por_dia' ||
              field.name == 'stock' ||
              field.name == 'capacidad' ||
              field.name == 'duracion_minutos') &&
          number < 0) {
        return 'El valor no puede ser negativo';
      }
    }

    return null;
  }

  List<String> get _hourOptions {
    return List.generate(48, (index) {
      final hour = (index ~/ 2).toString().padLeft(2, '0');
      final minute = index.isEven ? '00' : '30';
      return '$hour:$minute';
    });
  }

  List<String?> _scheduleParts(String value) {
    final parts = value.split(RegExp(r'\s*-\s*|\s+a\s+'));
    return [
      parts.isNotEmpty && _hourOptions.contains(parts.first.trim())
          ? parts.first.trim()
          : null,
      parts.length > 1 && _hourOptions.contains(parts[1].trim())
          ? parts[1].trim()
          : null,
    ];
  }

  Widget _scheduleField(BusinessField field) {
    final controller = _controllers[field.name]!;
    final parts = _scheduleParts(controller.text);
    String? start = parts[0];
    String? end = parts[1];

    void update() {
      controller.text = start != null && end != null ? '$start - $end' : '';
    }

    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            value: start,
            decoration: InputDecoration(
              labelText: '${field.label} inicio',
              prefixIcon: Icon(field.icon),
            ),
            items: _hourOptions
                .map((hour) => DropdownMenuItem(value: hour, child: Text(hour)))
                .toList(),
            onChanged: (value) {
              setState(() {
                start = value;
                update();
              });
            },
            validator: (_) {
              if (field.required && controller.text.isEmpty) {
                return 'Selecciona inicio';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            value: end,
            decoration: const InputDecoration(
              labelText: 'Hora de cierre',
              prefixIcon: Icon(Icons.lock_clock),
            ),
            items: _hourOptions
                .map((hour) => DropdownMenuItem(value: hour, child: Text(hour)))
                .toList(),
            onChanged: (value) {
              setState(() {
                end = value;
                update();
              });
            },
            validator: (_) {
              if (field.required && controller.text.isEmpty) {
                return 'Selecciona cierre';
              }
              if (start != null && end != null && start == end) {
                return 'Debe ser diferente';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final body = <String, dynamic>{};
      for (final field in widget.fields) {
        body[field.name] = _fieldValue(field);
      }

      if (_exists) {
        await ApiService.put(widget.updatePath, body);
      } else {
        await ApiService.post(widget.createPath, body);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _exists
                ? '${widget.title} actualizado correctamente'
                : '${widget.title} registrado correctamente',
          ),
        ),
      );
      await _reload();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<void>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
              onRetry: _reload,
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  _Header(
                    icon: widget.icon,
                    color: widget.color,
                    title: _exists ? widget.title : 'Registra ${widget.title.toLowerCase()}',
                    subtitle: _exists
                        ? widget.subtitle
                        : 'Aún no tienes este perfil creado. Completa el formulario para activar sus opciones.',
                  ),
                  const SizedBox(height: 18),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        for (final field in widget.fields) ...[
                          if (field.isBool)
                            SwitchListTile(
                              value: _boolValues[field.name] ?? false,
                              onChanged: (value) {
                                setState(() => _boolValues[field.name] = value);
                              },
                              title: Text(field.label),
                              secondary: Icon(field.icon),
                            )
                          else if (field.name == 'horario_atencion')
                            _scheduleField(field)
                          else
                            TextFormField(
                              controller: _controllers[field.name],
                              maxLines: field.multiline ? 3 : 1,
                              keyboardType: field.isNumber
                                  ? const TextInputType.numberWithOptions(decimal: true)
                                  : TextInputType.text,
                              decoration: InputDecoration(
                                labelText: field.label,
                                prefixIcon: Icon(field.icon),
                              ),
                              validator: (value) => _validateField(field, value),
                            ),
                          const SizedBox(height: 12),
                        ],
                        Align(
                          child: ElevatedButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: Icon(_exists ? Icons.save : Icons.add_business),
                            label: Text(_saving
                                ? 'Guardando...'
                                : _exists
                                    ? 'Guardar cambios'
                                    : 'Registrar'),
                          ),
                        ),
                      ],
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

class _Header extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _Header({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.85),
            Colors.teal.withOpacity(0.75),
          ],
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withOpacity(0.16),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
