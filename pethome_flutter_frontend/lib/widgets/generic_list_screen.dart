import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'app_error.dart';
import 'loading_view.dart';

class GenericListScreen extends StatefulWidget {
  final String title;
  final String path;
  final bool auth;

  const GenericListScreen({
    super.key,
    required this.title,
    required this.path,
    this.auth = true,
  });

  @override
  State<GenericListScreen> createState() => _GenericListScreenState();
}

class _GenericListScreenState extends State<GenericListScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.get(widget.path, auth: widget.auth);
  }

  void _reload() {
    setState(() {
      _future = ApiService.get(widget.path, auth: widget.auth);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(message: snapshot.error.toString(), onRetry: _reload);
          }

          final data = snapshot.data;
          final List items = data is List ? data : [];

          if (items.isEmpty) {
            return const Center(child: Text('No hay datos para mostrar'));
          }

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = Map<String, dynamic>.from(items[index]);
                final title = item['nombre'] ??
                    item['titulo'] ??
                    item['correo'] ??
                    item['descripcion'] ??
                    'Registro ${index + 1}';

                return Card(
                  child: ListTile(
                    title: Text(title.toString()),
                    subtitle: Text(
                      item.entries
                          .take(4)
                          .map((e) => '${e.key}: ${e.value}')
                          .join('\n'),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
