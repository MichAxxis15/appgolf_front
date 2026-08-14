/// Producto rentable/consumible devuelto por GET /productos (tipo EQUIPO,
/// CADDIE o ACCESORIO).
class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.stock,
    required this.precio,
    required this.descripcion,
    required this.img,
    required this.tipo,
  });

  final String id;
  final String nombre;
  final int stock;
  final double precio;
  final String? descripcion;
  final String? img;
  final String tipo;

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'].toString(),
      nombre: json['nombre'] as String,
      stock: json['stock'] as int,
      precio: _parsePrecio(json['precio']),
      descripcion: json['descripcion'] as String?,
      img: json['img'] as String?,
      tipo: json['tipo'] as String,
    );
  }

  // El backend serializa el campo Decimal como número o como string según
  // el ORM; se acepta cualquiera de las dos formas.
  static double _parsePrecio(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.parse(value);
    throw FormatException('precio inválido: $value');
  }
}
