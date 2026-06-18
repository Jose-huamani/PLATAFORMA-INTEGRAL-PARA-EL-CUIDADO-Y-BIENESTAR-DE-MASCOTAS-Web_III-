import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/cart_service.dart';
import '../../widgets/app_ui.dart';
import 'mis_pedidos_screen.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  bool _saving = false;

  Future<void> _finalizarCompra() async {
    if (CartService.items.isEmpty) return;
    setState(() => _saving = true);

    try {
      final productos = CartService.items
          .map((item) => {
                'id_producto': item.idProducto,
                'cantidad': item.cantidad,
              })
          .toList();

      await ApiService.post('/pedidos', {
        'productos': productos,
        'metodo_pago': 'Efectivo',
        'direccion_entrega': 'Mi domicilio',
        'observacion': '',
      });

      CartService.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido registrado correctamente')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MisPedidosScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = CartService.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi carrito'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Vaciar carrito',
            onPressed: items.isEmpty
                ? null
                : () => setState(() {
                      CartService.clear();
                    }),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: items.isEmpty
              ? const AppEmptyState(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Carrito vacío',
                  message: 'Agrega productos desde la tienda para crear un pedido.',
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppSectionHeader(
                      icon: Icons.shopping_cart,
                      title: 'Resumen de compra',
                      subtitle: '${items.length} productos en el carrito',
                      color: Colors.green,
                    ),
                    const SizedBox(height: 14),
                    for (final item in items)
                      Card(
                        child: ListTile(
                          title: Text(item.nombre),
                          subtitle: Text(
                            'Stock disponible: ${item.stock}\nSubtotal: Bs ${item.subtotal.toStringAsFixed(2)}',
                          ),
                          isThreeLine: true,
                          leading: const CircleAvatar(
                            child: Icon(Icons.shopping_bag),
                          ),
                          trailing: Wrap(
                            spacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              IconButton(
                                tooltip: 'Quitar',
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () {
                                  setState(() {
                                    if (item.cantidad > 1) item.cantidad--;
                                  });
                                },
                              ),
                              Text(
                                item.cantidad.toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                tooltip: 'Agregar',
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () {
                                  setState(() {
                                    if (item.cantidad < item.stock) item.cantidad++;
                                  });
                                },
                              ),
                              IconButton(
                                tooltip: 'Eliminar',
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  setState(() {
                                    CartService.remove(item.idProducto);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Total: Bs ${CartService.total().toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: _saving ? null : _finalizarCompra,
                              icon: const Icon(Icons.shopping_cart_checkout),
                              label: Text(_saving ? 'Procesando...' : 'Finalizar'),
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
  }
}
