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

  List _normalizarItems(dynamic data) {
    if (data is List) return data;

    if (data is Map) {
      const listKeys = [
        'items',
        'data',
        'usuarios',
        'productos',
        'pedidos',
        'reservas',
        'solicitudes',
        'mascotas',
        'refugios',
        'veterinarias',
        'veterinarios',
        'tiendas',
        'hoteles',
        'peluquerias',
        'servicios',
        'donaciones',
        'emergencias',
        'citas',
        'adopciones',
        'reportes',
      ];

      for (final key in listKeys) {
        final value = data[key];
        if (value is List) return value;
      }

      return [data];
    }

    return [];
  }

  String _itemTitle(Map<String, dynamic> item, int index) {
    final value = item['nombre'] ??
        item['titulo'] ??
        item['correo'] ??
        item['descripcion'] ??
        item['estado'] ??
        item['estado_pedido'] ??
        item['estado_reserva'] ??
        item['estado_solicitud'] ??
        'Registro ${index + 1}';

    return value.toString();
  }

  String _itemSubtitle(Map<String, dynamic> item) {
    return item.entries
        .where((entry) => !_isTechnicalKey(entry.key))
        .where(
          (entry) =>
              entry.value == null ||
              (entry.value is! List && entry.value is! Map),
        )
        .take(4)
        .map((entry) => '${_label(entry.key)}: ${entry.value ?? 'No registrado'}')
        .join('\n');
  }

  bool _isTechnicalKey(String key) {
    return key.startsWith('id_') ||
        key == 'id' ||
        key == 'estado' ||
        key == 'creado_en' ||
        key == 'actualizado_en';
  }

  String _label(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return '${word[0].toUpperCase()}${word.substring(1)}';
        })
        .join(' ');
  }

  void _showDetails(Map<String, dynamic> item, String title) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        final entries = item.entries
            .where((entry) => !_isTechnicalKey(entry.key))
            .where(
              (entry) =>
                  entry.value == null ||
                  (entry.value is! List && entry.value is! Map),
            )
            .toList();

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (entries.isEmpty)
                    const Text('No hay más detalles para mostrar')
                  else
                    for (final entry in entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${_label(entry.key)}: ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: entry.value?.toString() ?? 'No registrado',
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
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
          final List items = _normalizarItems(data);

          if (items.isEmpty) {
            return const Center(child: Text('No hay datos para mostrar'));
          }

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final rawItem = items[index];
                    final item = rawItem is Map
                        ? Map<String, dynamic>.from(rawItem)
                        : {'valor': rawItem};
                    final title = _itemTitle(item, index);

                    final subtitle = _itemSubtitle(item);

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.16),
                          child: const Icon(Icons.list_alt),
                        ),
                        title: Text(title),
                        subtitle: subtitle.isEmpty ? null : Text(subtitle),
                        trailing: const Icon(Icons.info_outline),
                        onTap: () => _showDetails(item, title),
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
