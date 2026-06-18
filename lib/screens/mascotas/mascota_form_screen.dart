import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class MascotaFormScreen extends StatefulWidget {
  final Map<String, dynamic>? mascota;

  const MascotaFormScreen({super.key, this.mascota});

  @override
  State<MascotaFormScreen> createState() => _MascotaFormScreenState();
}

class _MascotaFormScreenState extends State<MascotaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _edad = TextEditingController();
  final _peso = TextEditingController();
  final _color = TextEditingController();
  final _estadoSalud = TextEditingController();
  final _foto = TextEditingController();
  String? _especie;
  String? _raza;
  String? _sexo;
  bool _loading = false;

  static const especies = ['Perro', 'Gato', 'Ave', 'Conejo', 'Hamster', 'Otro'];
  static const razas = [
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

  bool get isEdit => widget.mascota != null;

  @override
  void initState() {
    super.initState();
    final m = widget.mascota;
    if (m != null) {
      _nombre.text = m['nombre']?.toString() ?? '';
      _especie = _valueOrNull(especies, m['especie']);
      _raza = _valueOrNull(razas, m['raza']);
      _sexo = _valueOrNull(const ['Macho', 'Hembra'], m['sexo']);
      _edad.text = m['edad']?.toString() ?? '';
      _peso.text = m['peso']?.toString() ?? '';
      _color.text = m['color']?.toString() ?? '';
      _estadoSalud.text = m['estado_salud']?.toString() ?? '';
      _foto.text = m['foto_principal']?.toString() ?? '';
    }
  }

  String? _valueOrNull(List<String> values, dynamic raw) {
    final value = raw?.toString();
    return values.contains(value) ? value : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final data = {
      'nombre': _nombre.text.trim(),
      'especie': _especie,
      'raza': _raza,
      'sexo': _sexo,
      'edad': int.tryParse(_edad.text.trim()) ?? 0,
      'peso': double.tryParse(_peso.text.trim()) ?? 0,
      'color': _color.text.trim(),
      'estado_salud': _estadoSalud.text.trim(),
      'foto_principal': _foto.text.trim().isEmpty ? null : _foto.text.trim(),
    };

    try {
      if (isEdit) {
        await ApiService.put('/mascotas/${widget.mascota!['id_mascota']}', data);
      } else {
        await ApiService.post('/mascotas', data);
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _edad.dispose();
    _peso.dispose();
    _color.dispose();
    _estadoSalud.dispose();
    _foto.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    IconData icon = Icons.info,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return 'Obligatorio';
        }
        if (keyboardType == TextInputType.number &&
            value != null &&
            value.trim().isNotEmpty &&
            num.tryParse(value.trim()) == null) {
          return 'Ingresa un número válido';
        }
        return null;
      },
    );
  }

  Widget _combo({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      items: options
          .map((option) => DropdownMenuItem(value: option, child: Text(option)))
          .toList(),
      onChanged: _loading ? null : onChanged,
      validator: (value) => value == null ? 'Selecciona una opción' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Editar mascota' : 'Registrar mascota')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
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
                        child: Icon(Icons.pets, size: 32),
                      ),
                      const SizedBox(height: 16),
                      _field(_nombre, 'Nombre', icon: Icons.pets),
                      const SizedBox(height: 12),
                      _combo(
                        label: 'Especie',
                        icon: Icons.category,
                        value: _especie,
                        options: especies,
                        onChanged: (value) => setState(() => _especie = value),
                      ),
                      const SizedBox(height: 12),
                      _combo(
                        label: 'Raza',
                        icon: Icons.badge,
                        value: _raza,
                        options: razas,
                        onChanged: (value) => setState(() => _raza = value),
                      ),
                      const SizedBox(height: 12),
                      _combo(
                        label: 'Sexo',
                        icon: Icons.wc,
                        value: _sexo,
                        options: const ['Macho', 'Hembra'],
                        onChanged: (value) => setState(() => _sexo = value),
                      ),
                      const SizedBox(height: 12),
                      _field(
                        _edad,
                        'Edad',
                        keyboardType: TextInputType.number,
                        icon: Icons.cake,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        _peso,
                        'Peso',
                        keyboardType: TextInputType.number,
                        icon: Icons.monitor_weight,
                      ),
                      const SizedBox(height: 12),
                      _field(_color, 'Color', icon: Icons.palette),
                      const SizedBox(height: 12),
                      _field(
                        _estadoSalud,
                        'Estado de salud',
                        icon: Icons.health_and_safety,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        _foto,
                        'URL de foto',
                        icon: Icons.image,
                        required: false,
                      ),
                      const SizedBox(height: 20),
                      Align(
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _save,
                          icon: const Icon(Icons.save),
                          label: Text(_loading ? 'Guardando...' : 'Guardar'),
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
