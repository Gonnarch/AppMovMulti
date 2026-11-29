import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import 'form_screen.dart';

/// Pantalla principal: lista los productos (READ) y permite eliminar (DELETE).
class ListaScreen extends StatefulWidget {
  const ListaScreen({super.key});

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  List<Producto> _productos = [];
  bool _cargando = true;
  String _filtro = '';

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  // ---------------- READ ----------------
  Future<void> _cargarProductos() async {
    try {
      final lista = await DatabaseHelper.instance.obtenerTodos();
      if (!mounted) return;
      setState(() {
        _productos = lista;
        _cargando = false;
      });
    } catch (e) {
      debugPrint('Error al leer la BD: $e');
      if (!mounted) return;
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error con la base de datos: $e')),
      );
    }
  }

  List<Producto> get _filtrados => _productos
      .where((p) => p.nombre.toLowerCase().contains(_filtro.toLowerCase()))
      .toList();

  /// Abre el formulario. Si recibe un producto, es para editar (UPDATE).
  Future<void> _abrirFormulario([Producto? producto]) async {
    final guardado = await Navigator.push<bool>(
      context,
      rutaAnimada(FormScreen(producto: producto)),
    );
    if (guardado == true) _cargarProductos();
  }

  Future<bool> _preguntarEliminar(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.fondo2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.delete_forever_rounded,
            color: AppColors.rosa, size: 40),
        title: const Text('Eliminar producto',
            style: TextStyle(color: Colors.white)),
        content: Text(
          '¿Seguro que deseas eliminar "${producto.nombre}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Cancelar', style: TextStyle(color: Colors.white70)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.rosa),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    return confirmar ?? false;
  }

  // ---------------- DELETE ----------------
  Future<void> _eliminar(Producto producto) async {
    setState(() => _productos.removeWhere((p) => p.id == producto.id));
    await DatabaseHelper.instance.eliminar(producto.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.fondo2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text('"${producto.nombre}" eliminado',
            style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalStock = _productos.fold<int>(0, (s, p) => s + p.stock);
    final valorTotal =
        _productos.fold<double>(0, (s, p) => s + p.precio * p.stock);

    return Scaffold(
      body: FondoAnimado(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Encabezado ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Mi Inventario',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800)),
                          SizedBox(height: 4),
                          Text('CRUD con SQLite • Flutter',
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 14)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient:
                            const LinearGradient(colors: AppColors.acento),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.inventory_2_rounded,
                          color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),

              // ---------- Estadísticas ----------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    _Estadistica(
                        icono: Icons.category_rounded,
                        valor: '${_productos.length}',
                        etiqueta: 'Productos',
                        color: const Color(0xFF00C6FF)),
                    const SizedBox(width: 10),
                    _Estadistica(
                        icono: Icons.layers_rounded,
                        valor: '$totalStock',
                        etiqueta: 'Stock',
                        color: const Color(0xFF38EF7D)),
                    const SizedBox(width: 10),
                    _Estadistica(
                        icono: Icons.payments_rounded,
                        valor: 'S/ ${valorTotal.toStringAsFixed(0)}',
                        etiqueta: 'Valor',
                        color: const Color(0xFFFFD200)),
                  ],
                ),
              ),

              // ---------- Buscador ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _filtro = v),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Buscar producto...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon:
                        const Icon(Icons.search_rounded, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withAlpha(25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: AppColors.rosa, width: 1.5),
                    ),
                  ),
                ),
              ),

              // ---------- Lista ----------
              Expanded(child: _construirLista()),
            ],
          ),
        ),
      ),
      floatingActionButton: BotonGradiente(
        texto: 'Nuevo',
        icono: Icons.add_rounded,
        onPressed: () => _abrirFormulario(), // CREATE
      ),
    );
  }

  Widget _construirLista() {
    if (_cargando) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.rosa));
    }

    final lista = _filtrados;
    if (lista.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 90, color: Colors.white.withAlpha(80)),
            const SizedBox(height: 12),
            Text(
              _productos.isEmpty
                  ? 'Aún no hay productos\nToca "Nuevo" para agregar uno'
                  : 'Sin resultados para "$_filtro"',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: lista.length,
      itemBuilder: (context, i) {
        final p = lista[i];
        return TweenAnimationBuilder<double>(
          key: ValueKey('anim_${p.id}'),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 350 + (i * 70).clamp(0, 500)),
          curve: Curves.easeOutCubic,
          builder: (context, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(
                offset: Offset(0, 30 * (1 - v)), child: child),
          ),
          child: Dismissible(
            key: ValueKey(p.id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => _preguntarEliminar(p),
            onDismissed: (_) => _eliminar(p),
            background: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFFF512F), Color(0xFFDD2476)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.delete_rounded,
                  color: Colors.white, size: 30),
            ),
            child: _ProductoCard(
              producto: p,
              onTap: () => _abrirFormulario(p), // UPDATE
              onEliminar: () async {
                if (await _preguntarEliminar(p)) _eliminar(p); // DELETE
              },
            ),
          ),
        );
      },
    );
  }
}

/// Tarjeta pequeña de estadística del encabezado.
class _Estadistica extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;
  final Color color;

  const _Estadistica({
    required this.icono,
    required this.valor,
    required this.etiqueta,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Vidrio(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        radio: 18,
        child: Column(
          children: [
            Icon(icono, color: color, size: 24),
            const SizedBox(height: 6),
            FittedBox(
              child: Text(valor,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ),
            Text(etiqueta,
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de cada producto en la lista.
class _ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onTap;
  final VoidCallback onEliminar;

  const _ProductoCard({
    required this.producto,
    required this.onTap,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final p = producto;
    final gradiente = AppColors.gradientePara(p.id);

    final Color colorStock;
    final String textoStock;
    if (p.stock == 0) {
      colorStock = const Color(0xFFFF5E62);
      textoStock = 'Agotado';
    } else if (p.stock < 5) {
      colorStock = const Color(0xFFFFB347);
      textoStock = 'Stock: ${p.stock}';
    } else {
      colorStock = const Color(0xFF38EF7D);
      textoStock = 'Stock: ${p.stock}';
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(40)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Hero(
                  tag: 'avatar_${p.id}',
                  child: Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradiente,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: gradiente.last.withAlpha(90),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        p.nombre.isNotEmpty ? p.nombre[0].toUpperCase() : '?',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _Etiqueta(
                            icono: Icons.sell_rounded,
                            texto: 'S/ ${p.precio.toStringAsFixed(2)}',
                            color: const Color(0xFF00C6FF),
                          ),
                          _Etiqueta(
                            icono: Icons.layers_rounded,
                            texto: textoStock,
                            color: colorStock,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onEliminar,
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: Colors.white70,
                  tooltip: 'Eliminar',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta de color (precio / stock).
class _Etiqueta extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color color;

  const _Etiqueta(
      {required this.icono, required this.texto, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: color),
          const SizedBox(width: 4),
          Text(texto,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
