import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({super.key});

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  final _correo = TextEditingController();
  final _codigo = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _codeGenerated = false;
  String? _codigoPrueba;

  Future<void> _solicitarCodigo() async {
    setState(() => _loading = true);
    try {
      final data = await AuthService.recuperarPassword(_correo.text.trim());
      setState(() {
        _codeGenerated = true;
        if (data is Map && data['codigo_recuperacion'] != null) {
          _codigoPrueba = data['codigo_recuperacion'].toString();
        }
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Código generado correctamente')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _restablecer() async {
    setState(() => _loading = true);
    try {
      await AuthService.restablecerPassword(
        correo: _correo.text.trim(),
        codigo: _codigo.text.trim(),
        passwordNueva: _password.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contraseña restablecida')));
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
    _correo.dispose();
    _codigo.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar contraseña')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _correo, decoration: const InputDecoration(labelText: 'Correo')),
            const SizedBox(height: 14),
            if (!_codeGenerated)
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _loading ? null : _solicitarCodigo, child: const Text('Solicitar código'))),
            if (_codeGenerated) ...[
              if (_codigoPrueba != null) Text('Código de prueba: $_codigoPrueba', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              TextField(controller: _codigo, decoration: const InputDecoration(labelText: 'Código')),
              const SizedBox(height: 14),
              TextField(controller: _password, decoration: const InputDecoration(labelText: 'Nueva contraseña'), obscureText: true),
              const SizedBox(height: 14),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _loading ? null : _restablecer, child: const Text('Restablecer contraseña'))),
            ]
          ],
        ),
      ),
    );
  }
}
