import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// En web se reemplaza la fábrica de BD por la versión WebAssembly.
Future<void> configurarBaseDatos() async {
  databaseFactory = databaseFactoryFfiWeb;
}
