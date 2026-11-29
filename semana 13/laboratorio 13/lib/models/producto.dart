/// Modelo que representa una fila de la tabla "productos".
class Producto {
  final int? id; // null cuando aún no se ha guardado (lo genera SQLite)
  final String nombre;
  final double precio;
  final int stock;

  Producto({
    this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
  });

  /// Objeto -> Map (para insertar/actualizar en SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
    };
  }

  /// Map (fila de SQLite) -> Objeto
  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      precio: (map['precio'] as num).toDouble(),
      stock: map['stock'] as int,
    );
  }
}
