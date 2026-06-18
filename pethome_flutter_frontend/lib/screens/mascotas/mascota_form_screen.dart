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
  final _especie = TextEditingController();
  final _raza = TextEditingController();
  final _sexo = TextEditingController();
  final _edad = TextEditingController();
  final _peso = TextEditingController();
  final _color = TextEditingController();
  final _estadoSalud = TextEditingController();
  bool _loading = false;

  bool get isEdit => widget.mascota != null;

  @override
  void initState() {
    super.initState();
    final m = widget.mascota;
    if (m != null) {
      _nombre.text = m['nombre']?.toString() ?? '';
      _especie.text = m['especie']?.toString() ?? '';
      _raza.text = m['raza']?.toString() ?? '';
      _sexo.text = m['sexo']?.toString() ?? '';
      _edad.text = m['edad']?.toString() ?? '';
      _peso.text = m['peso']?.toString() ?? '';
      _color.text = m['color']?.toString() ?? '';
      _estadoSalud.text = m['estado_salud']?.toString() ?? '';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final data = {
      'nombre': _nombre.text.trim(),
      'especie': _especie.text.trim(),
      'raza': _raza.text.trim(),
      'sexo': _sexo.text.trim(),
      'edad': int.tryParse(_edad.text.trim()) ?? 0,
      'peso': double.tryParse(_peso.text.trim()) ?? 0,
      'color': _color.text.trim(),
      'estado_salud': _estadoSalud.text.trim(),
      'foto_principal': null,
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _especie.dispose();
    _raza.dispose();
    _sexo.dispose();
    _edad.dispose();
    _peso.dispose();
    _color.dispose();
    _estadoSalud.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
        validator: (v) => v == null || v.trim().isEmpty ? 'Obligatorio' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Editar mascota' : 'Registrar mascota')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(_nombre, 'Nombre'),
              _field(_especie, 'Especie'),
              _field(_raza, 'Raza'),
              _field(_sexo, 'Sexo'),
              _field(_edad, 'Edad', keyboardType: TextInputType.number),
              _field(_peso, 'Peso', keyboardType: TextInputType.number),
              _field(_color, 'Color'),
              _field(_estadoSalud, 'Estado de salud'),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  child: Text(_loading ? 'Guardando...' : 'Guardar'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
