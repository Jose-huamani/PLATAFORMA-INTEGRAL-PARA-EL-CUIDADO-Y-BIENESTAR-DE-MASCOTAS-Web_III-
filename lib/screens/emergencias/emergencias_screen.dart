import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class EmergenciasScreen extends StatefulWidget {
  const EmergenciasScreen({super.key});

  @override
  State<EmergenciasScreen> createState() => _EmergenciasScreenState();
}

class _EmergenciasScreenState extends State<EmergenciasScreen> {
  late Future<_EmergencyData> _future;
  String _role = '';

  bool get _isVet => _role == 'veterinaria' || _role == 'administrador';
  bool get _isOwner => _role == 'propietario' || _role == 'administrador';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_EmergencyData> _load() async {
    final user = await StorageService.getUser();
    _role = (user['rol'] ?? '').trim().toLowerCase();

    if (_isVet) {
      final results = await Future.wait<dynamic>([
        ApiService.get('/emergencias/recibidas').catchError((_) => []),
        ApiService.get('/emergencias/publicas-pendientes').catchError((_) => []),
      ]);
      return _EmergencyData(
        received: _asList(results[0]),
        publicPending: _asList(results[1]),
      );
    }

    return _EmergencyData(
      mine: _asList(await ApiService.get('/emergencias/mis-emergencias')),
    );
  }

  List _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'];
    if (data is Map && data['emergencias'] is List) return data['emergencias'];
    return [];
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  String _text(dynamic value) {
    if (value == null) return 'No registrado';
    final text = value.toString().trim();
    return text.isEmpty ? 'No registrado' : text;
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'atendida':
        return Colors.green;
      case 'cancelada':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  Future<void> _cancel(int id) async {
    await ApiService.put('/emergencias/$id/cancelar', {
      'observacion': 'Cancelada desde la app',
    });
    _reload();
  }

  Future<void> _takePublic(int id) async {
    await ApiService.put('/emergencias/$id/tomar-publica', {
      'observacion': 'Veterinaria en camino',
    });
    _reload();
  }

  Future<void> _attend(int id) async {
    await ApiService.put('/emergencias/$id/atender', {
      'observacion': 'Emergencia atendida',
    });
    _reload();
  }

  Future<void> _openCreateForm() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const _CreateEmergencyScreen()),
    );
    if (changed == true && mounted) _reload();
  }

  Widget _empty(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber, size: 64, color: Colors.orange),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required List items,
    required bool publicList,
  }) {
    if (items.isEmpty) return _empty('No hay $title por ahora');

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          );
        }

        final item = Map<String, dynamic>.from(items[index - 1]);
        return _EmergencyCard(
          item: item,
          publicList: publicList,
          isVet: _isVet,
          isOwner: _isOwner,
          onCancel: () => _cancel(int.parse(item['id_emergencia'].toString())),
          onTake: () => _takePublic(int.parse(item['id_emergencia'].toString())),
          onAttend: () => _attend(int.parse(item['id_emergencia'].toString())),
          statusColor: _statusColor,
          text: _text,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergencias veterinarias')),
      floatingActionButton: _isOwner
          ? FloatingActionButton.extended(
              onPressed: _openCreateForm,
              icon: const Icon(Icons.add_alert),
              label: const Text('Nueva'),
            )
          : null,
      body: FutureBuilder<_EmergencyData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
              onRetry: _reload,
            );
          }

          final data = snapshot.data ?? const _EmergencyData();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: RefreshIndicator(
                onRefresh: () async => _reload(),
                child: _isVet
                    ? DefaultTabController(
                        length: 2,
                        child: Column(
                          children: [
                            const TabBar(
                              tabs: [
                                Tab(text: 'Públicas'),
                                Tab(text: 'Recibidas'),
                              ],
                            ),
                            Expanded(
                              child: TabBarView(
                                children: [
                                  _section(
                                    title: 'Emergencias públicas pendientes',
                                    items: data.publicPending,
                                    publicList: true,
                                  ),
                                  _section(
                                    title: 'Emergencias asignadas',
                                    items: data.received,
                                    publicList: false,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : _section(
                        title: 'Mis emergencias',
                        items: data.mine,
                        publicList: false,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmergencyData {
  final List mine;
  final List received;
  final List publicPending;

  const _EmergencyData({
    this.mine = const [],
    this.received = const [],
    this.publicPending = const [],
  });
}

class _EmergencyCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool publicList;
  final bool isVet;
  final bool isOwner;
  final VoidCallback onCancel;
  final VoidCallback onTake;
  final VoidCallback onAttend;
  final Color Function(String status) statusColor;
  final String Function(dynamic value) text;

  const _EmergencyCard({
    required this.item,
    required this.publicList,
    required this.isVet,
    required this.isOwner,
    required this.onCancel,
    required this.onTake,
    required this.onAttend,
    required this.statusColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final status = text(item['estado_emergencia']);
    final color = statusColor(status);
    final id = text(item['id_emergencia']);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.96, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(scale: value, child: child),
        );
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withOpacity(0.16),
                    child: Icon(Icons.emergency, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${text(item['mascota'])} - Emergencia #$id',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(status),
                    backgroundColor: color.withOpacity(0.16),
                    labelStyle: TextStyle(color: color),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(text(item['descripcion'])),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _MiniInfo(icon: Icons.pets, text: text(item['especie'])),
                  _MiniInfo(icon: Icons.badge, text: text(item['raza'])),
                  _MiniInfo(icon: Icons.person, text: text(item['propietario'])),
                  _MiniInfo(icon: Icons.phone, text: text(item['telefono'])),
                  _MiniInfo(icon: Icons.location_on, text: text(item['direccion'])),
                ],
              ),
              if (text(item['observacion']) != 'No registrado') ...[
                const SizedBox(height: 10),
                Text('Observación: ${text(item['observacion'])}'),
              ],
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (publicList && isVet)
                      FilledButton.icon(
                        onPressed: onTake,
                        icon: const Icon(Icons.directions_run),
                        label: const Text('Estoy en camino'),
                      ),
                    if (!publicList && isVet && status == 'Pendiente')
                      FilledButton.icon(
                        onPressed: onAttend,
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Atendida'),
                      ),
                    if (isOwner && status == 'Pendiente')
                      OutlinedButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(Icons.cancel),
                        label: const Text('Cancelar'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniInfo({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text == 'No registrado') return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }
}

class _CreateEmergencyScreen extends StatefulWidget {
  const _CreateEmergencyScreen();

  @override
  State<_CreateEmergencyScreen> createState() => _CreateEmergencyScreenState();
}

class _CreateEmergencyScreenState extends State<_CreateEmergencyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcion = TextEditingController();
  final _direccion = TextEditingController();
  late Future<List> _mascotasFuture;
  int? _idMascota;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _mascotasFuture = _loadMascotas();
  }

  Future<List> _loadMascotas() async {
    final data = await ApiService.get('/mascotas');
    if (data is List) return data;
    if (data is Map && data['mascotas'] is List) return data['mascotas'];
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  @override
  void dispose() {
    _descripcion.dispose();
    _direccion.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      await ApiService.post('/emergencias', {
        'id_mascota': _idMascota,
        'descripcion': _descripcion.text.trim(),
        'direccion': _direccion.text.trim().isEmpty ? null : _direccion.text.trim(),
      });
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
      appBar: AppBar(title: const Text('Nueva emergencia')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: FutureBuilder<List>(
            future: _mascotasFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingView();
              }
              final mascotas = snapshot.data ?? [];

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const CircleAvatar(
                            radius: 34,
                            child: Icon(Icons.add_alert, size: 34),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Publicar emergencia',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Todas las veterinarias podrán verla y tomar el caso.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 22),
                          DropdownButtonFormField<int>(
                            value: _idMascota,
                            decoration: const InputDecoration(
                              labelText: 'Mascota',
                              prefixIcon: Icon(Icons.pets),
                            ),
                            items: mascotas.map<DropdownMenuItem<int>>((raw) {
                              final item = Map<String, dynamic>.from(raw);
                              return DropdownMenuItem<int>(
                                value: int.parse(item['id_mascota'].toString()),
                                child: Text(item['nombre']?.toString() ?? 'Mascota'),
                              );
                            }).toList(),
                            onChanged: (value) => setState(() => _idMascota = value),
                            validator: (value) =>
                                value == null ? 'Selecciona una mascota' : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _direccion,
                            decoration: const InputDecoration(
                              labelText: 'Dirección o referencia',
                              prefixIcon: Icon(Icons.location_on),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _descripcion,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Descripción de la emergencia',
                              prefixIcon: Icon(Icons.description),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Describe la emergencia';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          Align(
                            child: ElevatedButton.icon(
                              onPressed: _saving ? null : _save,
                              icon: const Icon(Icons.send),
                              label: Text(_saving ? 'Publicando...' : 'Publicar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
