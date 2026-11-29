import 'package:flutter/material.dart';

import 'db/db_config.dart';
import 'screens/lista_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configurarBaseDatos(); // nativo en móvil, WebAssembly en Chrome
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD SQLite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: AppColors.azul,
        scaffoldBackgroundColor: AppColors.fondo1,
      ),
      home: const ListaScreen(),
    );
  }
}
