import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';

/// Clase Singleton que maneja la conexión y las operaciones CRUD con SQLite.
class DatabaseHelper {
  DatabaseHelper._(); // constructor privado
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;
  static const String _tabla = 'productos';

  /// Devuelve la BD abierta (la crea la primera vez).
  Future<Database> get database async {
    _database ??= await _initDB('tienda.db');
    return _database!;
  }

  Future<Database> _initDB(String nombreArchivo) async {
    final rutaBD = await getDatabasesPath();
    final ruta = join(rutaBD, nombreArchivo);

    return await openDatabase(
      ruta,
      version: 1,
      onCreate: _crearTablas,
    );
  }

  /// Se ejecuta solo una vez, cuando la BD no existe.
  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tabla (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        precio REAL NOT NULL,
        stock INTEGER NOT NULL
      )
    ''');
  }

  // ---------------- CREATE ----------------
  Future<int> insertar(Producto producto) async {
    final db = await database;
    final datos = producto.toMap()..remove('id'); // id lo genera SQLite
    return await db.insert(_tabla, datos);
  }

  // ---------------- READ ----------------
  Future<List<Producto>> obtenerTodos() async {
    final db = await database;
    final filas = await db.query(_tabla, orderBy: 'id DESC');
    return filas.map((fila) => Producto.fromMap(fila)).toList();
  }

  // ---------------- UPDATE ----------------
  Future<int> actualizar(Producto producto) async {
    final db = await database;
    return await db.update(
      _tabla,
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  // ---------------- DELETE ----------------
  Future<int> eliminar(int id) async {
    final db = await database;
    return await db.delete(
      _tabla,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
