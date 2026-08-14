import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:intl/intl.dart';

import '../../../models/producto.dart';
import '../../../models/producto_seleccionado.dart';
import '../../../services/producto_service.dart';
import '../../../utils/error_handler.dart';
import 'reserva_flow_state.dart';

final _formatoMoneda = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

/// Contenido reutilizable para los pasos de catálogo (equipo, caddies,
/// accesorios): pide `GET /productos?tipo=X`, muestra cada producto con un
/// selector de cantidad limitado por stock, y reporta el subtotal en vivo a
/// través de [onSubtotalChanged] para que el paso lo pinte en su bottomBar.
///
/// Las cantidades se guardan en `state.productosSeleccionados` (compartido
/// por los 3 pasos), así que volver atrás/adelante conserva lo elegido.
class ProductoStepContent extends StatefulWidget {
  const ProductoStepContent({
    super.key,
    required this.tipo,
    required this.state,
    required this.onSubtotalChanged,
    this.notaInformativa,
  });

  final String tipo;
  final ReservaFlowState state;
  final ValueChanged<double> onSubtotalChanged;
  final String? notaInformativa;

  @override
  State<ProductoStepContent> createState() => _ProductoStepContentState();
}

class _ProductoStepContentState extends State<ProductoStepContent> {
  late Future<List<Producto>> _productosFuture;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
    // Reporta de inmediato el subtotal de lo ya elegido (si se vuelve a
    // este paso), sin esperar a que responda el catálogo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onSubtotalChanged(_calcularSubtotal());
    });
  }

  void _cargarProductos() {
    _productosFuture = ProductoService().obtenerProductos(widget.tipo);
  }

  int _cantidadDe(Producto producto) {
    final index = widget.state.productosSeleccionados.indexWhere((p) => p.producto.id == producto.id);
    return index == -1 ? 0 : widget.state.productosSeleccionados[index].cantidad;
  }

  void _actualizarCantidad(Producto producto, int nuevaCantidad) {
    final seleccionados = widget.state.productosSeleccionados;
    final index = seleccionados.indexWhere((p) => p.producto.id == producto.id);

    setState(() {
      if (nuevaCantidad <= 0) {
        if (index != -1) seleccionados.removeAt(index);
      } else if (index != -1) {
        seleccionados[index].cantidad = nuevaCantidad;
      } else {
        seleccionados.add(ProductoSeleccionado(producto: producto, cantidad: nuevaCantidad));
      }
    });

    widget.onSubtotalChanged(_calcularSubtotal());
  }

  double _calcularSubtotal() {
    return widget.state.productosSeleccionados
        .where((p) => p.producto.tipo == widget.tipo)
        .fold(0.0, (total, p) => total + p.subtotal);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Producto>>(
      future: _productosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ErrorHandler.friendlyMessage(snapshot.error!),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => setState(_cargarProductos),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final productos = snapshot.data!;

        if (productos.isEmpty) {
          return const Center(child: Text('No hay productos disponibles.'));
        }

        return ListView(
          children: [
            for (final producto in productos)
              _ProductoRow(
                producto: producto,
                cantidad: _cantidadDe(producto),
                onCantidadChanged: (nueva) => _actualizarCantidad(producto, nueva),
              ),
            if (widget.notaInformativa != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.notaInformativa!,
                style: const TextStyle(fontSize: 13, color: AppColors.mediumGray),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ProductoRow extends StatelessWidget {
  const _ProductoRow({
    required this.producto,
    required this.cantidad,
    required this.onCantidadChanged,
  });

  final Producto producto;
  final int cantidad;
  final ValueChanged<int> onCantidadChanged;

  @override
  Widget build(BuildContext context) {
    final agotado = producto.stock <= 0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightGray, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 80,
              height: 80,
              child: producto.img == null
                  ? _ImagenPlaceholder()
                  : CachedNetworkImage(
                      imageUrl: producto.img!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) => _ImagenPlaceholder(),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                ),
                if (producto.descripcion != null && producto.descripcion!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    producto.descripcion!,
                    style: const TextStyle(fontSize: 13, color: AppColors.darkGray),
                  ),
                ],
                if (agotado) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'Agotado',
                    style: TextStyle(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Cant.', style: TextStyle(fontSize: 14, color: AppColors.black)),
                    const SizedBox(width: 8),
                    _CantidadStepper(
                      cantidad: cantidad,
                      stock: producto.stock,
                      onChanged: onCantidadChanged,
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: cantidad > 0 ? () => onCantidadChanged(0) : null,
                      child: Icon(
                        Icons.delete_outline,
                        size: 22,
                        color: cantidad > 0 ? AppColors.reserveProgressGreen : AppColors.lightGray,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _formatoMoneda.format(producto.precio),
                      style: const TextStyle(fontSize: 14, color: AppColors.black),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagenPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.lightGray,
      child: const Icon(Icons.image_not_supported_outlined, color: AppColors.mediumGray),
    );
  }
}

class _CantidadStepper extends StatelessWidget {
  const _CantidadStepper({
    required this.cantidad,
    required this.stock,
    required this.onChanged,
  });

  final int cantidad;
  final int stock;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final puedeRestar = cantidad > 0;
    final puedeSumar = cantidad < stock;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: puedeRestar ? () => onChanged(cantidad - 1) : null,
          child: Icon(
            Icons.remove_circle_outline,
            size: 24,
            color: puedeRestar ? AppColors.reserveProgressGreen : AppColors.lightGray,
          ),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$cantidad',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black),
          ),
        ),
        InkWell(
          onTap: puedeSumar ? () => onChanged(cantidad + 1) : null,
          child: Icon(
            Icons.add_circle_outline,
            size: 24,
            color: puedeSumar ? AppColors.reserveProgressGreen : AppColors.lightGray,
          ),
        ),
      ],
    );
  }
}
