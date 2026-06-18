import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import 'business_profile_screen.dart';

class OwnedItemsScreen extends StatefulWidget {
  final String title;
  final String emptyMessage;
  final String listPath;
  final String createPath;
  final String updatePathTemplate;
  final String deletePathTemplate;
  final String idKey;
  final IconData icon;
  final Color color;
  final List<BusinessField> fields;
  final String? prerequisitePath;
  final String? prerequisiteMessage;

  const OwnedItemsScreen({
    super.key,
    required this.title,
    required this.emptyMessage,
    required this.listPath,
    required this.createPath,
    required this.updatePathTemplate,
    required this.deletePathTemplate,
    required this.idKey,
    required this.icon,
    required this.color,
    required this.fields,
    this.prerequisitePath,
    this.prerequisiteMessage,
  });

  @override
  State<OwnedItemsScreen> createState() => _OwnedItemsScreenState();
}

class _OwnedItemsScreenState extends State<OwnedItemsScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = ApiService.get(widget.listPath);
  }

  List _normalizar(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      for (final key in [
        'data',
        'items',
        'productos',
        'servicios',
        'mascotas',
        'veterinarios',
        'publicaciones',
      ]) {
        final value = data[key];
        if (value is List) return value;
      }
    }
    return [];
  }

  String _path(String template, dynamic id) {
    return template.replaceAll('{id}', id.toString());
  }

  String _title(Map<String, dynamic> item, int index) {
    return (item['nombre'] ??
            item['titulo'] ??
            item['producto'] ??
            item['servicio'] ??
            'Registro ${index + 1}')
        .toString();
  }

  String _subtitle(Map<String, dynamic> item) {
    return item.entries
        .where((entry) => entry.key != widget.idKey)
        .where(
          (entry) =>
              entry.value == null ||
              (entry.value is! List && entry.value is! Map),
        )
        .take(5)
        .map((entry) => '${entry.key}: ${entry.value ?? 'No registrado'}')
        .join('\n');
  }

  Future<void> _openForm([Map<String, dynamic>? item]) async {
    if (item == null && !await _checkPrerequisite()) return;

    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _OwnedItemFormScreen(
          title: item == null ? 'Nuevo ${widget.title}' : 'Editar ${widget.title}',
          createPath: widget.createPath,
          updatePathTemplate: widget.updatePathTemplate,
          idKey: widget.idKey,
          fields: widget.fields,
          item: item,
        ),
      ),
    );

    if (changed == true && mounted) {
      setState(_reload);
    }
  }

  Future<bool> _checkPrerequisite() async {
    final path = widget.prerequisitePath;
    if (path == null) return true;

    try {
      await ApiService.get(path);
      return true;
    } catch (_) {
      if (!mounted) return false;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          icon: Icon(widget.icon),
          title: const Text('Primero registra tu perfil'),
          content: Text(
            widget.prerequisiteMessage ??
                'Antes de crear registros debes completar el perfil principal.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
      return false;
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final id = item[widget.idKey];
    if (id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: const Text('¿Seguro que deseas eliminar este registro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.delete(_path(widget.deletePathTemplate, id));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registro eliminado correctamente')),
      );
      setState(_reload);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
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
              onRetry: () => setState(_reload),
            );
          }

          final items = _normalizar(snapshot.data);
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(widget.icon, size: 70, color: widget.color),
                    const SizedBox(height: 16),
                    Text(
                      widget.emptyMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Crear ahora'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => setState(_reload),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final raw = items[index];
                    final item = raw is Map
                        ? Map<String, dynamic>.from(raw)
                        : {'valor': raw};

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: widget.color.withOpacity(0.16),
                          child: Icon(widget.icon, color: widget.color),
                        ),
                        title: Text(_title(item, index)),
                        subtitle: Text(_subtitle(item)),
                        isThreeLine: true,
                        trailing: Wrap(
                          spacing: 6,
                          children: [
                            IconButton.filledTonal(
                              tooltip: 'Editar',
                              onPressed: () => _openForm(item),
                              icon: const Icon(Icons.edit),
                            ),
                            IconButton.filledTonal(
                              tooltip: 'Eliminar',
                              onPressed: () => _delete(item),
                              icon: const Icon(Icons.delete),
                              style: IconButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                            ),
                          ],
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

class _OwnedItemFormScreen extends StatefulWidget {
  final String title;
  final String createPath;
  final String updatePathTemplate;
  final String idKey;
  final List<BusinessField> fields;
  final Map<String, dynamic>? item;

  const _OwnedItemFormScreen({
    required this.title,
    required this.createPath,
    required this.updatePathTemplate,
    required this.idKey,
    required this.fields,
    this.item,
  });

  @override
  State<_OwnedItemFormScreen> createState() => _OwnedItemFormScreenState();
}

class _OwnedItemFormScreenState extends State<_OwnedItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _boolValues = {};
  late final Future<List> _categoriasFuture;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _categoriasFuture = _loadCategorias();
    for (final field in widget.fields) {
      final value = widget.item?[field.name];
      if (field.isBool) {
        _boolValues[field.name] = value == 1 || value == true;
      } else {
        _controllers[field.name] = TextEditingController(
          text: value?.toString() ?? '',
        );
      }
    }
  }

  Future<List> _loadCategorias() async {
    if (!widget.fields.any((field) => field.name == 'id_categoria')) {
      return [];
    }

    final data = await ApiService.get('/categorias-productos');
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'];
    if (data is Map && data['categorias'] is List) return data['categorias'];
    return [];
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  dynamic _fieldValue(BusinessField field) {
    if (field.isBool) return (_boolValues[field.name] ?? false) ? 1 : 0;
    final value = _controllers[field.name]?.text.trim() ?? '';
    if (value.isEmpty) return null;
    if (field.isNumber) return num.tryParse(value) ?? value;
    return value;
  }

  String? _validateField(BusinessField field, String? value) {
    final text = value?.trim() ?? '';
    if (field.required && text.isEmpty) return 'Campo obligatorio';
    if (text.isEmpty) return null;

    if (field.isNumber) {
      final number = num.tryParse(text);
      if (number == null) return 'Ingresa un número válido';
      if ((field.name == 'precio' ||
              field.name == 'stock' ||
              field.name == 'edad' ||
              field.name == 'id_categoria' ||
              field.name == 'id_usuario' ||
              field.name == 'duracion_minutos') &&
          number < 0) {
        return 'El valor no puede ser negativo';
      }
    }

    if (field.name == 'sexo' &&
        text.isNotEmpty &&
        text != 'Macho' &&
        text != 'Hembra') {
      return 'Usa Macho o Hembra';
    }

    return null;
  }

  List<String>? _staticOptionsFor(BusinessField field) {
    switch (field.name) {
      case 'especie':
        return const ['Perro', 'Gato', 'Ave', 'Conejo', 'Hamster', 'Otro'];
      case 'raza':
        return const [
          'Mestizo',
          'Labrador',
          'Golden Retriever',
          'Pastor Alemán',
          'Bulldog',
          'Poodle',
          'Chihuahua',
          'Persa',
          'Siamés',
          'Angora',
          'Canario',
          'Loro',
          'Otro',
        ];
      case 'sexo':
        return const ['Macho', 'Hembra'];
      case 'estado_adopcion':
        return const ['Disponible', 'En proceso', 'Adoptada'];
      default:
        return null;
    }
  }

  Widget _categoryDropdown(BusinessField field) {
    return FutureBuilder<List>(
      future: _categoriasFuture,
      builder: (context, snapshot) {
        final categorias = snapshot.data ?? [];
        final current = _controllers[field.name]?.text.trim();
        final values = categorias
            .map((item) => Map<String, dynamic>.from(item))
            .where((item) => item['id_categoria'] != null)
            .toList();
        final selected = values.any(
          (item) => item['id_categoria'].toString() == current,
        )
            ? current
            : null;

        return DropdownButtonFormField<String>(
          value: selected,
          decoration: InputDecoration(
            labelText: field.label,
            prefixIcon: Icon(field.icon),
          ),
          items: values.map((item) {
            return DropdownMenuItem<String>(
              value: item['id_categoria'].toString(),
              child: Text(item['nombre']?.toString() ?? 'Categoría'),
            );
          }).toList(),
          onChanged: (value) {
            _controllers[field.name]?.text = value ?? '';
          },
          validator: (value) {
            if (field.required && (value == null || value.isEmpty)) {
              return 'Selecciona una categoría';
            }
            return null;
          },
        );
      },
    );
  }

  Widget _staticDropdown(BusinessField field, List<String> options) {
    final current = _controllers[field.name]?.text.trim();
    final selected = options.contains(current) ? current : null;

    return DropdownButtonFormField<String>(
      value: selected,
      decoration: InputDecoration(
        labelText: field.label,
        prefixIcon: Icon(field.icon),
      ),
      items: options
          .map((option) => DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              ))
          .toList(),
      onChanged: (value) {
        _controllers[field.name]?.text = value ?? '';
      },
      validator: (value) {
        if (field.required && (value == null || value.isEmpty)) {
          return 'Selecciona una opción';
        }
        return null;
      },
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

      if (widget.item == null) {
        await ApiService.post(widget.createPath, body);
      } else {
        final id = widget.item![widget.idKey];
        final path = widget.updatePathTemplate.replaceAll('{id}', id.toString());
        await ApiService.put(path, body);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(18),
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
                  else if (field.name == 'id_categoria')
                    _categoryDropdown(field)
                  else if (_staticOptionsFor(field) != null)
                    _staticDropdown(field, _staticOptionsFor(field)!)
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
                    icon: const Icon(Icons.save),
                    label: Text(_saving ? 'Guardando...' : 'Guardar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
