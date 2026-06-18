import '../models/cart_item.dart';

class CartService {

  static final List<CartItem> items = [];

  static void add(CartItem item) {

    final index = items.indexWhere(
      (e) => e.idProducto == item.idProducto,
    );

    if (index >= 0) {

      if (items[index].cantidad <
          items[index].stock) {

        items[index].cantidad++;
      }

    } else {

      items.add(item);
    }
  }

  static void remove(int idProducto) {

    items.removeWhere(
      (e) => e.idProducto == idProducto,
    );
  }

  static double total() {

    return items.fold(
      0,
      (sum, item) =>
          sum + item.subtotal,
    );
  }

  static int count() {

    return items.fold(
      0,
      (sum, item) =>
          sum + item.cantidad,
    );
  }

  static void clear() {

    items.clear();
  }
}