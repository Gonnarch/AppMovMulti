// Elige la configuración de SQLite según la plataforma:
// - Android / iOS: sqflite nativo (no necesita nada extra).
// - Web (Chrome): sqflite_common_ffi_web (SQLite compilado a WebAssembly).
export 'db_config_movil.dart' if (dart.library.js_interop) 'db_config_web.dart';
