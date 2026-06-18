import 'package:flutter/material.dart';
import '../../services/cart_service.dart';
import '../../services/api_service.dart';
import 'mis_pedidos_screen.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() =>
      _CarritoScreenState();
}

class _CarritoScreenState
    extends State<CarritoScreen> {

  Future<void> finalizarCompra() async {

    try {

      final productos = CartService.items
          .map(
            (item) => {
              "id_producto":
                  item.idProducto,

              "cantidad":
                  item.cantidad,
            },
          )
          .toList();

      await ApiService.post(
        '/pedidos',
        {
          "productos": productos,
          "metodo_pago": "Efectivo",
          "direccion_entrega": "Mi domicilio",
          "observacion": "",
        },
      );

      CartService.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Pedido registrado correctamente',
          ),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const MisPedidosScreen(),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text(e.toString()),
        ),
      );
    }
  
  }


  @override
  Widget build(BuildContext context) {

    final items = CartService.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi Carrito'     
        ),
        actions: [

  IconButton(
    icon: const Icon(
      Icons.delete_sweep,
    ),

    onPressed: () {

      setState(() {

        CartService.clear();
      });
    },
  ),
  
],
      ),

      body: items.isEmpty
          ? const Center(
              child: Text(
                'Carrito vacío',
              ),
            )
          : Column(
              children: [

                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,

                    itemBuilder:
                        (context, index) {

                      final item =
                          items[index];

                      return Card(
                        margin:
                            const EdgeInsets.all(
                                8),

                        child: ListTile(

                          title: Text(
                            item.nombre,
                          ),

                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [

Row(
  children: [

    IconButton(
      icon: const Icon(
        Icons.remove_circle_outline,
      ),
      onPressed: () {

        setState(() {

          if (item.cantidad > 1) {
            item.cantidad--;
          }
        });
      },
    ),

    Text(
      item.cantidad.toString(),
      style: const TextStyle(
        fontWeight: FontWeight.bold,
      ),
    ),

    IconButton(
      icon: const Icon(
        Icons.add_circle_outline,
      ),
      onPressed: () {

        setState(() {

          if (item.cantidad <
              item.stock) {

            item.cantidad++;
          }
        });
      },
    ),
  ],
),
Text(
  'Stock disponible: ${item.stock}',
),


                              Text(
                                'Subtotal: Bs ${item.subtotal.toStringAsFixed(2)}',
                              ),
                            ],
                          ),

                          trailing:
                              IconButton(
                            icon:
                                const Icon(
                              Icons.delete,
                            ),

                            onPressed: () {

                              setState(() {

                                CartService.remove(
                                  item.idProducto,
                                );
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Container(
                  padding:
                      const EdgeInsets.all(
                          16),

                  child: Column(
                    children: [

                      
Container(
  padding: const EdgeInsets.all(16),

  child: Column(
    children: [

      Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),

        child: Text(
          'Total: Bs ${CartService.total().toStringAsFixed(2)}',

          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      const SizedBox(
        height: 12,
      ),

      SizedBox(
        width: double.infinity,

        child: ElevatedButton(

onPressed: finalizarCompra,

          child: const Text(
            'Finalizar Compra',
          ),
        ),
      ),
    ],
  ),

                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}