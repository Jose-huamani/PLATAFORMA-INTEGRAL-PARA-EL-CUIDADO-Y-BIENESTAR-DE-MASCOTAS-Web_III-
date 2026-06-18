import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class ReceivedAction {
  final String label;
  final IconData icon;
  final Color color;
  final String Function(Map<String, dynamic> item) pathBuilder;
  final Map<String, dynamic> Function(String note) bodyBuilder;
  final bool onlyPending;
  final bool onlyConfirmed;

  const ReceivedAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.pathBuilder,
    required this.bodyBuilder,
    this.onlyPending = false,
    this.onlyConfirmed = false,
  });
}

class ReceivedRequestsScreen extends StatefulWidget {
  final String title;
  final String listPath;
  final String idKey;
  final IconData icon;
  final Color color;
  final List<String> titleKeys;
  final List<String> detailKeys;
  final String statusKey;
  final List<ReceivedAction> actions;

  const ReceivedRequestsScreen({
    super.key,
    required this.title,
    required this.listPath,
    required this.idKey,
    required this.icon,
    required this.color,
    required this.titleKeys,
    required this.detailKeys,
    required this.statusKey,
    required this.actions,
  });

  @override
  State<ReceivedRequestsScreen> createState() => _ReceivedRequestsScreenState();
}

class _ReceivedRequestsScreenState extends State<ReceivedRequestsScreen> {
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
        'citas',
        'reservas',
        'solicitudes',
        'pedidos',
      ]) {
        final value = data[key];
        if (value is List) return value;
      }
    }
    return [];
  }

  String _value(Map<String, dynamic> item, String key) {
    final value = item[key];
    if (value == null || value.toString().trim().isEmpty) {
      return 'No registrado';
    }
    return value.toString();
  }

  String _title(Map<String, dynamic> item, int index) {
    for (final key in widget.titleKeys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return 'Registro ${index + 1}';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'confirmada':
      case 'aprobada':
      case 'pagado':
      case 'enviado':
        return Colors.green;
      case 'cancelada':
      case 'rechazada':
      case 'cancelado':
        return Colors.red;
      case 'finalizada':
      case 'entregado':
        return Colors.blue;
      default:
        return widget.color;
    }
  }

  bool _showAction(ReceivedAction action, String status) {
    final normalized = status.toLowerCase();
    if (action.onlyPending) return normalized == 'pendiente';
    if (action.onlyConfirmed) return normalized == 'confirmada';
    return true;
  }

  Future<String?> _askNote(String title) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Observación opcional',
            prefixIcon: Icon(Icons.notes),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  Future<void> _runAction(
    Map<String, dynamic> item,
    ReceivedAction action,
  ) async {
    final note = await _askNote(action.label);
    if (note == null) return;

    try {
      await ApiService.put(
        action.pathBuilder(item),
        action.bodyBuilder(note),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${action.label} correctamente')),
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
                    Icon(widget.icon, color: widget.color, size: 72),
                    const SizedBox(height: 16),
                    Text(
                      'No hay registros recibidos todavía',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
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
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final raw = items[index];
                    final item = raw is Map
                        ? Map<String, dynamic>.from(raw)
                        : {'valor': raw};
                    final status = _value(item, widget.statusKey);
                    final actions = widget.actions
                        .where((action) => _showAction(action, status))
                        .toList();

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      widget.color.withOpacity(0.16),
                                  child: Icon(widget.icon, color: widget.color),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _title(item, index),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Chip(
                                        label: Text(status),
                                        backgroundColor: _statusColor(status)
                                            .withOpacity(0.18),
                                        labelStyle: TextStyle(
                                          color: _statusColor(status),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            for (final key in widget.detailKeys)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('$key: ${_value(item, key)}'),
                              ),
                            if (actions.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final action in actions)
                                    OutlinedButton.icon(
                                      onPressed: () => _runAction(item, action),
                                      icon: Icon(
                                        action.icon,
                                        color: action.color,
                                      ),
                                      label: Text(action.label),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: action.color,
                                        side: BorderSide(color: action.color),
                                      ),
                                    ),
                                ],
                              ),
                            ],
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
