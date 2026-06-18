import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import 'mascota_form_screen.dart';

class MascotasScreen extends StatefulWidget {
  const MascotasScreen({super.key});

  @override
  State<MascotasScreen> createState() => _MascotasScreenState();
}

class _MascotasScreenState extends State<MascotasScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ApiService.get('/mascotas');
  }

  Future<void> _delete(int id) async {
    try {
      await ApiService.delete('/mascotas/$id');
      setState(_load);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _openForm([Map<String, dynamic>? mascota]) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => MascotaFormScreen(mascota: mascota)));
    setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis mascotas')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) return AppError(message: snapshot.error.toString(), onRetry: () => setState(_load));

          final items = snapshot.data is List ? snapshot.data as List : [];
          if (items.isEmpty) return const Center(child: Text('Todavía no tienes mascotas registradas'));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final mascota = Map<String, dynamic>.from(items[index]);
              final id = mascota['id_mascota'];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.pets)),
                  title: Text(mascota['nombre']?.toString() ?? 'Mascota'),
                  subtitle: Text('${mascota['especie'] ?? ''} - ${mascota['raza'] ?? ''}\nEdad: ${mascota['edad'] ?? ''}'),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _openForm(mascota);
                      if (value == 'delete' && id != null) _delete(id);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Editar')),
                      PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
