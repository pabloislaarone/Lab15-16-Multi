// Foto del producto que sirve la API (http://servidor/img/...).
// Mientras carga muestra un indicador y, si no hay foto o falla,
// muestra el ícono de la categoría.
import 'package:flutter/cupertino.dart';

import '../data/api_service.dart';
import '../theme/app_theme.dart';

class ProductoImagen extends StatelessWidget {
  final String? ruta;
  final IconData iconoRespaldo;
  final String categoria;
  final double size;
  final double radius;

  const ProductoImagen({
    super.key,
    required this.ruta,
    required this.iconoRespaldo,
    required this.categoria,
    this.size = 64,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.categoria(categoria);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.fill.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: (ruta == null || ruta!.isEmpty)
          ? _respaldo(color)
          : Padding(
              padding: EdgeInsets.all(size * 0.08),
              child: Image.network(
                ApiService.urlImagen(ruta)!,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, progreso) {
                  if (progreso == null) return child;
                  return const Center(child: CupertinoActivityIndicator());
                },
                // Si la foto no existe, se muestra solo el ícono de la categoría
                errorBuilder: (_, __, ___) => Center(
                  child: Icon(iconoRespaldo, size: size * 0.42, color: color),
                ),
              ),
            ),
    );
  }

  Widget _respaldo(Color color) {
    return Container(
      color: color.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Icon(iconoRespaldo, size: size * 0.42, color: color),
    );
  }
}
