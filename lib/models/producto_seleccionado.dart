import 'producto.dart';

/// Un producto elegido por el usuario en los pasos 4-6 (equipo, caddies,
/// accesorios) junto con la cantidad seleccionada.
class ProductoSeleccionado {
  ProductoSeleccionado({required this.producto, required this.cantidad});

  final Producto producto;
  int cantidad;

  double get subtotal => producto.precio * cantidad;
}
