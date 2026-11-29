# Laboratorio S13 – CRUD con SQLite

App Multiplataforma (Flutter) · **Carlos Daniel Carbajal Durand** · C24 sección A · Tecsup

Inventario de productos (nombre, precio, stock) con persistencia local en **SQLite**
usando `sqflite`. Diseño oscuro con fondo animado, tarjetas tipo vidrio,
animaciones de entrada, buscador y estadísticas en tiempo real.

## Cómo ejecutar
```bash
flutter create . --platforms=web          # solo si vas a correr en Chrome (android/ ya viene)
flutter pub get
dart run sqflite_common_ffi_web:setup      # solo para web: copia sqlite3.wasm a web/
flutter run -d chrome                      # o en emulador Android
```

## Estructura
```
lib/
├── main.dart                   Punto de entrada + tema oscuro
├── models/producto.dart        Modelo + toMap / fromMap
├── db/
│   ├── database_helper.dart    Singleton: conexión, tabla y métodos CRUD
│   ├── db_config.dart          Import condicional móvil / web
│   ├── db_config_movil.dart    sqflite nativo
│   └── db_config_web.dart      sqflite en WebAssembly (Chrome)
├── theme/app_theme.dart        Colores, fondo animado, vidrio, botón gradiente, transición
└── screens/
    ├── lista_screen.dart       READ + DELETE (buscador, estadísticas, deslizar para borrar)
    └── form_screen.dart        CREATE + UPDATE (validaciones, avatar dinámico)
```

## Operaciones CRUD
| Operación | Método (`DatabaseHelper`) | SQL equivalente | Dónde se usa |
|-----------|---------------------------|-----------------|--------------|
| Create | `insertar()` | `INSERT INTO productos ...` | Botón **Nuevo** → Guardar |
| Read   | `obtenerTodos()` | `SELECT * FROM productos ORDER BY id DESC` | Lista principal |
| Update | `actualizar()` | `UPDATE productos SET ... WHERE id = ?` | Tocar un producto → Actualizar |
| Delete | `eliminar()` | `DELETE FROM productos WHERE id = ?` | Ícono 🗑 o deslizar a la izquierda |

## Tabla
```sql
CREATE TABLE productos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  precio REAL NOT NULL,
  stock INTEGER NOT NULL
);
```

## Evidencias de ejecución
App corriendo en Chrome (`flutter run -d chrome`) con la base SQLite en WebAssembly.

### 1. Lista vacía (inicio)
La base de datos se crea y aún no hay registros.
![Lista vacía](evidencias/01_lista_vacia.jpg)

### 2. CREATE – Nuevo producto
Formulario con validaciones; el avatar toma la inicial del nombre.
![Crear producto](evidencias/02_crear_producto.jpg)

### 3. READ – Lista de productos
Registros leídos desde SQLite, estadísticas en tiempo real y etiquetas de stock (verde / naranja / Agotado).
![Lista de productos](evidencias/03_lista_productos.jpg)

### 4. UPDATE – Editar producto
Se cambia el stock del lapicero de 3 a 25.
![Editar producto](evidencias/04_editar_producto.jpg)

### 5. UPDATE – Producto actualizado
El stock y el valor total del inventario se actualizan.
![Producto actualizado](evidencias/05_producto_actualizado.jpg)

### 6. DELETE – Confirmar eliminación
![Eliminar producto](evidencias/06_eliminar_producto.jpg)

### 7. Persistencia tras recargar
Después de eliminar y recargar la página los datos siguen guardados en SQLite.
![Persistencia](evidencias/07_persistencia_recarga.jpg)

### 8. Buscador
Filtra la lista por nombre.
![Buscar producto](evidencias/08_buscar_producto.jpg)
