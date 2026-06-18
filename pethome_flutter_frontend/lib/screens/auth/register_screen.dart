import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _password = TextEditingController();
  final _telefono = TextEditingController();
  final _direccion = TextEditingController();
  int _idRol = 2;
  bool _loading = false;

  final roles = const {
    2: 'Propietario',
    3: 'Refugio',
    4: 'Veterinaria',
    //5: 'Veterinario',
    6: 'Tienda',
    7: 'Peluqueria',
    8: 'Hotel', 
  };

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.register({
        'nombre': _nombre.text.trim(),
        'correo': _correo.text.trim(),
        'password': _password.text.trim(),
        'telefono': _telefono.text.trim(),
        'direccion': _direccion.text.trim(),
        'id_rol': _idRol,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario registrado correctamente')));
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _password.dispose();
    _telefono.dispose();
    _direccion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nombre, decoration: const InputDecoration(labelText: 'Nombre'), validator: (v) => v!.isEmpty ? 'Obligatorio' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _correo, decoration: const InputDecoration(labelText: 'Correo'), validator: (v) => v!.isEmpty ? 'Obligatorio' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _password, decoration: const InputDecoration(labelText: 'Contraseña'), obscureText: true, validator: (v) => v!.length < 6 ? 'Mínimo 6 caracteres' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _telefono, decoration: const InputDecoration(labelText: 'Teléfono')),
              const SizedBox(height: 12),
              TextFormField(controller: _direccion, decoration: const InputDecoration(labelText: 'Dirección')),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _idRol,
                decoration: const InputDecoration(labelText: 'Rol'),
                items: roles.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (value) => setState(() => _idRol = value ?? 2),
              ),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _loading ? null : _registrar, child: Text(_loading ? 'Registrando...' : 'Registrar'))),
            ],
          ),
        ),
      ),
    );
  }
}
