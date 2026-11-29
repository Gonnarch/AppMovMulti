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
