import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';

class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({super.key});

  @override
  State<MisPedidosScreen> createState() => _MisPedidosScreenState();
}

class _MisPedidosScreenState extends State<MisPedidosScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  void _cargarPedidos() {
    _future = ApiService.get('/pedidos/mis-pedidos');
    
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['pedidos'] is List) {
      return data['pedidos'];
    }

    if (data is Map && data['data'] is List) {
      return data['data'];
    }

    return [];
  }

  String _texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    final texto = valor.toString();
    return texto.trim().isEmpty ? 'No registrado' : texto;
  }

  String _precio(dynamic valor) {
    if (valor == null) return '0.00';
    final numero = double.tryParse(valor.toString()) ?? 0;
    return numero.toStringAsFixed(2);
  }

  Color _estadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'confirmado':
      case 'confirmada':
        return Colors.green;
      case 'enviado':
        return Colors.blue;
      case 'entregado':
        return Colors.teal;
      case 'cancelado':
      case 'cancelada':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _cancelarPedido(Map<String, dynamic> pedido) async {
    final idPedido = pedido['id_pedido'];

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar pedido'),
        content: const Text('¿Seguro que deseas cancelar este pedido?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await ApiService.put(
        '/pedidos/$idPedido/cancelar',
        {},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pedido cancelado correctamente'),
        ),
      );

      setState(_cargarPedidos);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _refrescar() async {
    setState(_cargarPedidos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis pedidos'),
      ),
      body: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return AppError(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
            );
          }

          final pedidos = _normalizarLista(snapshot.data);

          if (pedidos.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No tienes pedidos registrados'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: pedidos.length,
              itemBuilder: (context, index) {
                final pedido = Map<String, dynamic>.from(pedidos[index]);

                final idPedido = _texto(pedido['id_pedido']);
                final tienda = _texto(
                  pedido['nombre_tienda'] ?? pedido['tienda'],
                );
                final total = _precio(
                  pedido['total'] ?? pedido['monto_total'] ?? pedido['precio_total'],
                );
                final metodoPago = _texto(pedido['metodo_pago']);
                final direccion = _texto(pedido['direccion_entrega']);
                final observacion = _texto(pedido['observacion']);
                final fecha = _texto(
                  pedido['fecha_pedido'] ?? pedido['creado_en'],
                );
                final estado = _texto(
                  pedido['estado_pedido'] ?? pedido['estado'],
                );

                final colorEstado = _estadoColor(estado);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colorEstado.withOpacity(0.15),
                              child: Icon(
                                Icons.receipt_long,
                                color: colorEstado,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Pedido #$idPedido',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: colorEstado.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                estado,
                                style: TextStyle(
                                  color: colorEstado,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        _InfoLine(
                          icon: Icons.store,
                          label: 'Tienda',
                          value: tienda,
                        ),
                        _InfoLine(
                          icon: Icons.attach_money,
                          label: 'Total',
                          value: 'Bs. $total',
                        ),
                        _InfoLine(
                          icon: Icons.payment,
                          label: 'Pago',
                          value: metodoPago,
                        ),
                        _InfoLine(
                          icon: Icons.location_on,
                          label: 'Dirección',
                          value: direccion,
                        ),
                        _InfoLine(
                          icon: Icons.date_range,
                          label: 'Fecha',
                          value: fecha,
                        ),

                        if (observacion != 'No registrado') ...[
                          _InfoLine(
                            icon: Icons.notes,
                            label: 'Observación',
                            value: observacion,
                          ),
                        ],

                        if (estado.toLowerCase() == 'pendiente') ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: () => _cancelarPedido(pedido),
                              icon: const Icon(Icons.cancel),
                              label: const Text('Cancelar pedido'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                              ),
                            ),
                          ),
                        ],
                      ],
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

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}