import 'package:flutter_test/flutter_test.dart';

import 'package:crud_sqlite/models/producto.dart';

void main() {
  test('Producto se convierte a Map y de vuelta sin perder datos', () {
    final p = Producto(id: 1, nombre: 'Cuaderno', precio: 4.5, stock: 20);
    final copia = Producto.fromMap(p.toMap());

    expect(copia.id, 1);
    expect(copia.nombre, 'Cuaderno');
    expect(copia.precio, 4.5);
    expect(copia.stock, 20);
  });
}
