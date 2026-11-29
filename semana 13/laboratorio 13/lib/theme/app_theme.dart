import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Paleta de colores de la app.
class AppColors {
  static const fondo1 = Color(0xFF0F0C29);
  static const fondo2 = Color(0xFF302B63);
  static const fondo3 = Color(0xFF24243E);

  static const rosa = Color(0xFFFC466B);
  static const azul = Color(0xFF3F5EFB);
  static const acento = [rosa, azul];

  /// Gradientes para los avatares de cada producto.
  static const gradientes = [
    [Color(0xFF6A11CB), Color(0xFF2575FC)],
    [Color(0xFFFF512F), Color(0xFFDD2476)],
    [Color(0xFF11998E), Color(0xFF38EF7D)],
    [Color(0xFFF7971E), Color(0xFFFFD200)],
    [Color(0xFF00C6FF), Color(0xFF0072FF)],
    [Color(0xFFEE0979), Color(0xFFFF6A00)],
  ];

  static List<Color> gradientePara(int? id) =>
      gradientes[(id ?? 0) % gradientes.length];
}

/// Fondo con gradiente que gira lentamente y burbujas de color en movimiento.
class FondoAnimado extends StatefulWidget {
  final Widget child;
  const FondoAnimado({super.key, required this.child});

  @override
  State<FondoAnimado> createState() => _FondoAnimadoState();
}

class _FondoAnimadoState extends State<FondoAnimado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _burbuja(double tam, Color color) {
    return Container(
      width: tam,
      height: tam,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withAlpha(120), color.withAlpha(0)],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        final t = _ctrl.value * 2 * pi;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(cos(t), sin(t)),
              end: Alignment(-cos(t), -sin(t)),
              colors: const [
                AppColors.fondo1,
                AppColors.fondo2,
                AppColors.fondo3,
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 60 + 40 * sin(t),
                left: -80 + 40 * cos(t),
                child: _burbuja(280, AppColors.rosa),
              ),
              Positioned(
                bottom: 40 + 50 * cos(t),
                right: -90 + 40 * sin(t),
                child: _burbuja(320, AppColors.azul),
              ),
              Positioned(
                top: 300 + 60 * cos(t),
                right: 40 + 30 * sin(t),
                child: _burbuja(160, const Color(0xFF38EF7D)),
              ),
              Positioned.fill(child: child!),
            ],
          ),
        );
      },
    );
  }
}

/// Tarjeta tipo "vidrio" (glassmorphism).
class Vidrio extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radio;

  const Vidrio({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radio = 20,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radio),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(25),
            borderRadius: BorderRadius.circular(radio),
            border: Border.all(color: Colors.white.withAlpha(50)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Botón con gradiente y sombra de color.
class BotonGradiente extends StatelessWidget {
  final String texto;
  final IconData icono;
  final VoidCallback? onPressed;
  final bool cargando;

  const BotonGradiente({
    super.key,
    required this.texto,
    required this.icono,
    required this.onPressed,
    this.cargando = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.acento),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.rosa.withAlpha(110),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: cargando ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (cargando)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                else
                  Icon(icono, color: Colors.white),
                const SizedBox(width: 10),
                Text(
                  texto,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Transición de página con fade + deslizamiento.
Route<T> rutaAnimada<T>(Widget pagina) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) => pagina,
    transitionsBuilder: (_, anim, __, child) {
      final curva = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curva,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
              .animate(curva),
          child: child,
        ),
      );
    },
  );
}
