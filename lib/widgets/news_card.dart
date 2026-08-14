import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';

/// Card de noticia/anuncio: imagen + título + párrafo truncado + botón pill
/// "Saber más". Mismo patrón visual (fondo blanco, `borderRadius: 12`,
/// sombra sutil) que ya usan `detalle_reserva_screen.dart` y
/// `my_reserve_screen.dart` — no se inventa un estilo de card nuevo.
class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.imageAsset,
    required this.titulo,
    required this.descripcion,
    required this.onSaberMas,
    this.width = 300,
  });

  final String imageAsset;
  final String titulo;
  final String descripcion;
  final VoidCallback onSaberMas;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            // 4:3 en vez de la banda baja/ancha anterior — más cerca del
            // Figma, que muestra la imagen como bloque principal del card,
            // no como una franja delgada.
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.asset(
                imageAsset,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  descripcion,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.darkGray),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: onSaberMas,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.reservePrimary900,
                      foregroundColor: AppColors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Saber más',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
