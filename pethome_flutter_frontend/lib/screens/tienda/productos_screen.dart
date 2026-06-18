import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/loading_view.dart';
import 'pedido_form_screen.dart';
import 'mis_pedidos_screen.dart';
import '../../services/cart_service.dart';
import '../../models/cart_item.dart';
import 'carrito_screen.dart';
import 'mis_pedidos_screen.dart';
class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  void _cargarProductos() {
    _future = ApiService.get('/productos');
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;

    if (data is Map && data['productos'] is List) {
      return data['productos'];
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

  Color _stockColor(dynamic stock) {
    final cantidad = int.tryParse(stock.toString()) ?? 0;

    if (cantidad <= 0) return Colors.red;
    if (cantidad <= 5) return Colors.orange;
    return Colors.green;
  }

  Future<void> _refrescar() async {
    setState(_cargarProductos);
  }

  void _mostrarDetalle(Map<String, dynamic> producto) {
    final nombre = _texto(producto['nombre']);
    final descripcion = _texto(producto['descripcion']);
    final categoria = _texto(
      producto['nombre_categoria'] ?? producto['categoria'],
    );
    final tienda = _texto(
      producto['nombre_tienda'] ?? producto['tienda'],
    );
    final precio = _precio(producto['precio']);
    final stock = _texto(producto['stock']);

    showModalBottomSheet(
  isScrollControlled: true,
      context: context,
      showDragHandle: true,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: SingleChildScrollView(
  child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blue.withOpacity(0.15),
                    child: const Icon(
                      Icons.shopping_bag,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      nombre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              _InfoLine(
                icon: Icons.category,
                label: 'Categoría',
                value: categoria,
              ),
              _InfoLine(
                icon: Icons.store,
                label: 'Tienda',
                value: tienda,
              ),
              _InfoLine(
                icon: Icons.attach_money,
                label: 'Precio',
                value: 'Bs. $precio',
              ),
              _InfoLine(
                icon: Icons.inventory,
                label: 'Stock',
                value: stock,
              ),
const SizedBox(height: 10),

SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    icon: const Icon(
      Icons.add_shopping_cart,
    ),
    label: const Text(
      'Agregar al carrito',
    ),
    onPressed: () {

      CartService.add(
        CartItem(
          idProducto:
              producto['id_producto'],
          nombre:
              producto['nombre'],
          precio:
              double.parse(
            producto['precio']
                .toString(),
          ),
          stock:
              producto['stock'],
          cantidad: 1,
        ),
      );

      setState(() {});

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            '${producto['nombre']} agregado al carrito',
          ),
        ),
      );
    },
  ),
),

const SizedBox(height: 10),

Text(
  descripcion,
  style: const TextStyle(
    fontSize: 14,
  ),
),

const SizedBox(height: 18),

SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: () async {

      Navigator.pop(context);

      final creado =
          await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              PedidoFormScreen(
            producto: producto,
          ),
        ),
      );

      if (creado == true) {
        _refrescar();
      }
    },
    icon: const Icon(
      Icons.shopping_cart_checkout,
    ),
    label: const Text(
      'Comprar ahora',
    ),
  ),
),

            ],
  ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  title: const Text('Tienda'),

  actions: [
  IconButton(
    icon: const Icon(
      Icons.receipt_long,
    ),
    tooltip: 'Mis pedidos',
    onPressed: () {

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const MisPedidosScreen(),
        ),
      );
    },
  ),
    IconButton(

      icon: Stack(
        children: [

          const Icon(
            Icons.shopping_cart,
          ),

          if (CartService.count() > 0)

            Positioned(
              right: 0,
              child: Container(
                padding:
                    const EdgeInsets.all(2),

                decoration:
                    const BoxDecoration(
                  color: Colors.red,
                  shape:
                      BoxShape.circle,
                ),

                child: Text(
                  CartService.count()
                      .toString(),

                  style:
                      const TextStyle(
                    color:
                        Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
        ],
      ),

      onPressed: () {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const CarritoScreen(),
          ),
        ).then((_) {
          setState(() {});
        });
      },
    ),
  ],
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

          final productos = _normalizarLista(snapshot.data);

          if (productos.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('No hay productos registrados'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final producto = Map<String, dynamic>.from(productos[index]);

                final nombre = _texto(producto['nombre']);
                final descripcion = _texto(producto['descripcion']);
                final categoria = _texto(
                  producto['nombre_categoria'] ?? producto['categoria'],
                );
                final tienda = _texto(
                  producto['nombre_tienda'] ?? producto['tienda'],
                );
                final precio = _precio(producto['precio']);
                final stock = _texto(producto['stock']);
                final colorStock = _stockColor(producto['stock']);

                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _mostrarDetalle(producto),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.blue.withOpacity(0.15),
                                child: const Icon(
                                  Icons.shopping_bag,
                                  color: Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  nombre,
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
                                  color: colorStock.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Stock: $stock',
                                  style: TextStyle(
                                    color: colorStock,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          _InfoLine(
                            icon: Icons.category,
                            label: 'Categoría',
                            value: categoria,
                          ),
                          _InfoLine(
                            icon: Icons.store,
                            label: 'Tienda',
                            value: tienda,
                          ),
                          _InfoLine(
                            icon: Icons.attach_money,
                            label: 'Precio',
                            value: 'Bs. $precio',
                          ),
ElevatedButton.icon(

  icon:
      const Icon(
    Icons.add_shopping_cart,
  ),

  label:
      const Text(
    'Agregar',
  ),

  onPressed: () {

    CartService.add(

      CartItem(
        idProducto:
            producto['id_producto'],

        nombre:
            producto['nombre'],

        precio:
            double.parse(
          producto['precio']
              .toString(),
        ),

        stock:
            producto['stock'],

        cantidad: 1,
      ),
    );

    setState(() {});

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(
        content: Text(
          '${producto['nombre']} agregado',
        ),
      ),
    );
  },
),
                          const SizedBox(height: 8),

                          Text(
                            descripcion,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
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
          Icon(
            icon,
            size: 18,
            color: Colors.grey,
          ),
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