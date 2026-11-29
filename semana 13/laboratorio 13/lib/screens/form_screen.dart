import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';

/// Formulario para crear (CREATE) o editar (UPDATE) un producto.
class FormScreen extends StatefulWidget {
  final Producto? producto; // null = nuevo, con valor = editar

  const FormScreen({super.key, this.producto});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _stockCtrl;
  bool _guardando = false;

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _precioCtrl = TextEditingController(text: p?.precio.toString() ?? '');
    _stockCtrl = TextEditingController(text: p?.stock.toString() ?? '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final producto = Producto(
      id: widget.producto?.id,
      nombre: _nombreCtrl.text.trim(),
      precio: double.parse(_precioCtrl.text.trim()),
      stock: int.parse(_stockCtrl.text.trim()),
    );

    if (_esEdicion) {
      await DatabaseHelper.instance.actualizar(producto); // UPDATE
    } else {
      await DatabaseHelper.instance.insertar(producto); // CREATE
    }

    if (!mounted) return;
    Navigator.pop(context, true); // true = hubo cambios, recargar lista
  }

  InputDecoration _decoracion(String label, IconData icono) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icono, color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withAlpha(20),
      errorStyle: const TextStyle(color: Color(0xFFFF8A9B)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.rosa, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFFF8A9B)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gradiente = AppColors.gradientePara(widget.producto?.id);

    // Avatar que cambia su letra mientras se escribe el nombre
    final avatar = ValueListenableBuilder<TextEditingValue>(
      valueListenable: _nombreCtrl,
      builder: (context, valor, _) {
        final texto = valor.text.trim();
        return Container(
          width: 96,
          height: 96,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradiente,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: gradiente.last.withAlpha(120),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: texto.isEmpty
                ? const Icon(Icons.add_shopping_cart_rounded,
                    color: Colors.white, size: 40)
                : Text(texto[0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 44,
                        fontWeight: FontWeight.w800)),
          ),
        );
      },
    );

    return Scaffold(
      body: FondoAnimado(
        child: SafeArea(
          child: Column(
            children: [
              // ---------- Barra superior ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white),
                    ),
                    Text(
                      _esEdicion ? 'Editar producto' : 'Nuevo producto',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _esEdicion
                          ? Hero(
                              tag: 'avatar_${widget.producto!.id}',
                              child: avatar)
                          : avatar,
                      const SizedBox(height: 28),

                      // ---------- Formulario ----------
                      Vidrio(
                        padding: const EdgeInsets.all(20),
                        radio: 24,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _nombreCtrl,
                                style: const TextStyle(color: Colors.white),
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: _decoracion(
                                    'Nombre', Icons.shopping_bag_rounded),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Ingresa un nombre'
                                        : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _precioCtrl,
                                style: const TextStyle(color: Colors.white),
                                decoration: _decoracion(
                                    'Precio (S/)', Icons.sell_rounded),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                validator: (v) {
                                  final n = double.tryParse(v?.trim() ?? '');
                                  if (n == null || n < 0) {
                                    return 'Precio inválido';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _stockCtrl,
                                style: const TextStyle(color: Colors.white),
                                decoration: _decoracion(
                                    'Stock', Icons.layers_rounded),
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final n = int.tryParse(v?.trim() ?? '');
                                  if (n == null || n < 0) {
                                    return 'Stock inválido';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        child: BotonGradiente(
                          texto: _esEdicion ? 'Actualizar' : 'Guardar',
                          icono: _esEdicion
                              ? Icons.check_circle_rounded
                              : Icons.save_rounded,
                          cargando: _guardando,
                          onPressed: _guardar,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
