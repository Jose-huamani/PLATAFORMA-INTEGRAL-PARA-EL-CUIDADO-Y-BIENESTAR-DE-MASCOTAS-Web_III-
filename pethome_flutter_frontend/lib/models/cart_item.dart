class CartItem {
  final int idProducto;
  final String nombre;
  final double precio;
  final int stock;
  int cantidad;

  CartItem({
    required this.idProducto,
    required this.nombre,
    required this.precio,
    required this.stock,
    required this.cantidad,
  });

  double get subtotal => precio * cantidad;
}