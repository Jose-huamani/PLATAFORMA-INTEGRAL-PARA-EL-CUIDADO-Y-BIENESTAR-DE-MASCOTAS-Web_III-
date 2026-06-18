import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = AuthService.perfil();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) return AppError(message: snapshot.error.toString());
          final user = snapshot.data ?? {};
          return ListView(
            padding: const EdgeInsets.all(16),
            children: user.entries.map((e) => Card(child: ListTile(title: Text(e.key), subtitle: Text('${e.value}')))).toList(),
          );
        },
      ),
    );
  }
}
