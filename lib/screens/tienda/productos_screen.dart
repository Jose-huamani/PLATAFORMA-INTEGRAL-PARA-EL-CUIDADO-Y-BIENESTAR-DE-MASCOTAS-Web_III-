import 'package:flutter/material.dart';
import '../../models/cart_item.dart';
import '../../services/api_service.dart';
import '../../services/cart_service.dart';
import '../../utils/access_guard.dart';
import '../../widgets/app_error.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/loading_view.dart';
import 'carrito_screen.dart';
import 'mis_pedidos_screen.dart';
import 'pedido_form_screen.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  late Future<dynamic> _future;
  final _search = TextEditingController();
  String _query = '';
  String _category = 'Todas';
  String _order = 'Nombre';

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  void _cargarProductos() {
    _future = ApiService.get('/productos');
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refrescar() async {
    setState(_cargarProductos);
  }

  List _normalizarLista(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['productos'] is List) return data['productos'];
    if (data is Map && data['data'] is List) return data['data'];
    return [];
  }

  String _texto(dynamic valor) {
    if (valor == null) return 'No registrado';
    final texto = valor.toString();
    return texto.trim().isEmpty ? 'No registrado' : texto;
  }

  String _precio(dynamic valor) {
    final numero = double.tryParse(valor?.toString() ?? '') ?? 0;
    return numero.toStringAsFixed(2);
  }

  Color _stockColor(dynamic stock) {
    final cantidad = int.tryParse(stock?.toString() ?? '') ?? 0;
    if (cantidad <= 0) return Colors.red;
    if (cantidad <= 5) return Colors.orange;
    return Colors.green;
  }

  String _categoria(Map<String, dynamic> producto) {
    return _texto(producto['nombre_categoria'] ?? producto['categoria']);
  }

  List<String> _categorias(List productos) {
    final set = <String>{'Todas'};
    for (final raw in productos) {
      final producto = Map<String, dynamic>.from(raw);
      final category = _categoria(producto);
      if (category != 'No registrado') set.add(category);
    }
    return set.toList();
  }

  List _filtrarProductos(List productos) {
    final q = _query.trim().toLowerCase();
    final filtered = productos.where((raw) {
      final producto = Map<String, dynamic>.from(raw);
      final matchesText = q.isEmpty ||
          [
            producto['nombre'],
            producto['descripcion'],
            producto['nombre_tienda'],
            producto['tienda'],
            producto['nombre_categoria'],
            producto['categoria'],
          ].any((value) => value.toString().toLowerCase().contains(q));
      final matchesCategory =
          _category == 'Todas' || _categoria(producto) == _category;
      return matchesText && matchesCategory;
    }).toList();

    filtered.sort((a, b) {
      final pa = Map<String, dynamic>.from(a);
      final pb = Map<String, dynamic>.from(b);
      if (_order == 'Menor precio') {
        final va = double.tryParse(pa['precio']?.toString() ?? '') ?? 0;
        final vb = double.tryParse(pb['precio']?.toString() ?? '') ?? 0;
        return va.compareTo(vb);
      }
      if (_order == 'Mayor precio') {
        final va = double.tryParse(pa['precio']?.toString() ?? '') ?? 0;
        final vb = double.tryParse(pb['precio']?.toString() ?? '') ?? 0;
        return vb.compareTo(va);
      }
      return _texto(pa['nombre']).compareTo(_texto(pb['nombre']));
    });

    return filtered;
  }

  Future<void> _agregarCarrito(Map<String, dynamic> producto) async {
    if (!await AccessGuard.requireOwner(context)) return;

    CartService.add(
      CartItem(
        idProducto: producto['id_producto'],
        nombre: producto['nombre'],
        precio: double.tryParse(producto['precio']?.toString() ?? '') ?? 0,
        stock: producto['stock'],
        cantidad: 1,
      ),
    );

    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${_texto(producto['nombre'])} agregado')),
    );
  }

  Future<void> _comprarAhora(Map<String, dynamic> producto) async {
    if (!await AccessGuard.requireOwner(context)) return;

    final creado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PedidoFormScreen(producto: producto)),
    );

    if (creado == true) {
      _refrescar();
    }
  }

  Future<void> _openPedidos() async {
    if (!await AccessGuard.requireOwner(context)) return;
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MisPedidosScreen()),
    );
  }

  Future<void> _openCarrito() async {
    if (!await AccessGuard.requireOwner(context)) return;
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CarritoScreen()),
    ).then((_) => setState(() {}));
  }

  void _mostrarDetalle(Map<String, dynamic> producto) {
    final nombre = _texto(producto['nombre']);
    final descripcion = _texto(producto['descripcion']);
    final categoria = _texto(producto['nombre_categoria'] ?? producto['categoria']);
    final tienda = _texto(producto['nombre_tienda'] ?? producto['tienda']);
    final precio = _precio(producto['precio']);
    final stock = _texto(producto['stock']);
    final imagen = producto['imagen']?.toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ImageBox(imageUrl: imagen, icon: Icons.shopping_bag),
                  const SizedBox(height: 16),
                  Text(
                    nombre,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ChipInfo(label: 'Bs. $precio', color: Colors.green),
                      _ChipInfo(label: 'Stock: $stock', color: _stockColor(stock)),
                      _ChipInfo(label: categoria, color: Colors.blue),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _InfoLine(icon: Icons.store, label: 'Tienda', value: tienda),
                  _InfoLine(
                    icon: Icons.description,
                    label: 'Descripción',
                    value: descripcion,
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _agregarCarrito(producto);
                          },
                          icon: const Icon(Icons.add_shopping_cart),
                          label: const Text('Agregar'),
                        ),
                      ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _comprarAhora(producto);
                          },
                          icon: const Icon(Icons.shopping_cart_checkout),
                          label: const Text('Comprar'),
                        ),
                    ],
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
      appBar: AppBar(
        title: const Text('Tienda'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Mis pedidos',
            onPressed: _openPedidos,
          ),
          IconButton(
            tooltip: 'Carrito',
            onPressed: _openCarrito,
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart),
                if (CartService.count() > 0)
                  Positioned(
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        CartService.count().toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
              ],
            ),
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
          final filtered = _filtrarProductos(productos);
          final categories = _categorias(productos);

          if (productos.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No hay productos registrados')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refrescar,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final columns = width >= 980
                        ? 4
                        : width >= 720
                            ? 3
                            : 2;

                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        AppSectionHeader(
                          icon: Icons.store,
                          title: 'Catálogo PetHome',
                          subtitle: '${filtered.length} de ${productos.length} productos visibles',
                          color: Colors.green,
                        ),
                        const SizedBox(height: 14),
                        AppSearchField(
                          controller: _search,
                          hint: 'Buscar producto, tienda o categoría',
                          onChanged: (value) => setState(() => _query = value),
                        ),
                        const SizedBox(height: 12),
                        AppFilterChips(
                          options: categories,
                          selected: _category,
                          onSelected: (value) => setState(() => _category = value),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _order,
                          decoration: const InputDecoration(
                            labelText: 'Ordenar por',
                            prefixIcon: Icon(Icons.sort),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Nombre', child: Text('Nombre')),
                            DropdownMenuItem(value: 'Menor precio', child: Text('Menor precio')),
                            DropdownMenuItem(value: 'Mayor precio', child: Text('Mayor precio')),
                          ],
                          onChanged: (value) => setState(() => _order = value ?? 'Nombre'),
                        ),
                        const SizedBox(height: 16),
                        if (filtered.isEmpty)
                          const AppEmptyState(
                            icon: Icons.store,
                            title: 'Sin productos',
                            message: 'No hay productos que coincidan con la búsqueda.',
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filtered.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.82,
                            ),
                            itemBuilder: (context, index) {
                              final producto = Map<String, dynamic>.from(filtered[index]);
                              return _ProductCard(
                                producto: producto,
                                nombre: _texto(producto['nombre']),
                                descripcion: _texto(producto['descripcion']),
                                precio: _precio(producto['precio']),
                                stock: _texto(producto['stock']),
                                colorStock: _stockColor(producto['stock']),
                                categoria: _categoria(producto),
                                tienda: _texto(
                                  producto['nombre_tienda'] ?? producto['tienda'],
                                ),
                                onTap: () => _mostrarDetalle(producto),
                                onAdd: () => _agregarCarrito(producto),
                              );
                            },
                          ),
                      ],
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

class _ProductCard extends StatelessWidget {
  final Map<String, dynamic> producto;
  final String nombre;
  final String descripcion;
  final String precio;
  final String stock;
  final Color colorStock;
  final String categoria;
  final String tienda;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _ProductCard({
    required this.producto,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.stock,
    required this.colorStock,
    required this.categoria,
    required this.tienda,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final imagen = producto['imagen']?.toString();

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: _ImageBox(imageUrl: imagen, icon: Icons.shopping_bag),
            ),
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tienda,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Bs. $precio',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Agregar',
                          onPressed: onAdd,
                          icon: const Icon(Icons.add_shopping_cart),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageBox extends StatelessWidget {
  final String? imageUrl;
  final IconData icon;

  const _ImageBox({
    required this.imageUrl,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
      ),
      child: url == null || url.isEmpty
          ? Icon(icon, size: 48, color: Colors.grey)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(
                icon,
                size: 48,
                color: Colors.grey,
              ),
            ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  final String label;
  final Color color;

  const _ChipInfo({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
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
      padding: const EdgeInsets.only(bottom: 8),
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
                    style: const TextStyle(fontWeight: FontWeight.bold),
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
