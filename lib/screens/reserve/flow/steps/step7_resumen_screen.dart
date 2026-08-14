import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../models/invitado.dart';
import '../../../../models/producto_seleccionado.dart';
import '../reserva_pago_modal.dart';
import '../reserva_step_scaffold.dart';
import '../reserva_step_types.dart';

final _formatoMoneda = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

Widget buildStep7Resumen(ReservaStepArgs args) {
  return _Step7Resumen(args: args);
}

class _Step7Resumen extends StatefulWidget {
  const _Step7Resumen({required this.args});

  final ReservaStepArgs args;

  @override
  State<_Step7Resumen> createState() => _Step7ResumenState();
}

class _Step7ResumenState extends State<_Step7Resumen> {
  double _subtotalProductos() {
    return widget.args.state
        .productosActivos(widget.args.activeSteps)
        .fold(0.0, (total, p) => total + p.subtotal);
  }

  double _subtotalPases() {
    return widget.args.state
        .invitadosActivos(widget.args.activeSteps)
        .fold(0.0, (total, invitado) => total + invitado.costoPase);
  }

  double get _total => _subtotalProductos() + _subtotalPases();

  void _eliminarProducto(ProductoSeleccionado producto) {
    setState(() => widget.args.state.productosSeleccionados.remove(producto));
  }

  void _eliminarInvitado(Invitado invitado) {
    setState(() {
      final invitados = widget.args.state.invitados;
      final index = invitados.indexOf(invitado);
      if (index == -1) return;
      // Misma compactación que el paso 3: los invitados restantes suben y
      // las filas vacías quedan al final.
      invitados.removeAt(index);
      invitados.add(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productos = widget.args.state.productosActivos(widget.args.activeSteps);
    final invitados = widget.args.state.invitadosActivos(widget.args.activeSteps);
    final sinNada = productos.isEmpty && invitados.isEmpty;

    return ReservaStepScaffold(
      currentStep: widget.args.currentStep,
      totalSteps: widget.args.totalSteps,
      title: 'Resumen',
      onBack: widget.args.goBack,
      content: sinNada
          ? const Center(child: Text('No agregaste productos ni invitados.'))
          : ListView(
              children: [
                for (int i = 0; i < productos.length; i++)
                  _FilaResumen(
                    imagen: _ImagenProducto(url: productos[i].producto.img),
                    nombre: productos[i].producto.nombre,
                    descripcion: productos[i].producto.descripcion,
                    cantidad: productos[i].cantidad,
                    montoMostrado: productos[i].subtotal,
                    onEliminar: () => _eliminarProducto(productos[i]),
                  ),
                for (final invitado in invitados)
                  _FilaResumen(
                    imagen: const _AvatarInvitado(),
                    nombre: 'Pase de invitado - ${invitado.nombreCompleto}',
                    descripcion: invitado.formaPagoPase == FormaPagoPase.pase
                        ? 'Con pase'
                        : 'Con tarjeta',
                    cantidad: 1,
                    montoMostrado: invitado.costoPase,
                    onEliminar: () => _eliminarInvitado(invitado),
                  ),
              ],
            ),
      bottomBar: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: GoogleFonts.poppins(fontSize: 16, color: AppColors.black),
                ),
                Text(
                  _formatoMoneda.format(_total),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppColors.reserveProgressGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => mostrarModalDePago(
                context: context,
                state: widget.args.state,
                activeSteps: widget.args.activeSteps,
                goNext: widget.args.goNext,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.reserveProgressGreen,
                foregroundColor: AppColors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Proceder al pago',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaResumen extends StatelessWidget {
  const _FilaResumen({
    required this.imagen,
    required this.nombre,
    required this.descripcion,
    required this.cantidad,
    required this.montoMostrado,
    required this.onEliminar,
  });

  final Widget imagen;
  final String nombre;
  final String? descripcion;
  final int cantidad;
  final double montoMostrado;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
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
            child: SizedBox(width: 80, height: 80, child: imagen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                ),
                if (descripcion != null && descripcion!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    descripcion!,
                    style: const TextStyle(fontSize: 13, color: AppColors.darkGray),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Cant. $cantidad', style: const TextStyle(fontSize: 14, color: AppColors.black)),
                    const Spacer(),
                    InkWell(
                      onTap: onEliminar,
                      child: const Icon(Icons.delete_outline, size: 22, color: AppColors.reserveProgressGreen),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _formatoMoneda.format(montoMostrado),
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

class _ImagenProducto extends StatelessWidget {
  const _ImagenProducto({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null) return _placeholder();
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      placeholder: (context, url) => const Center(
        child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (context, url, error) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.lightGray,
      child: const Icon(Icons.image_not_supported_outlined, color: AppColors.mediumGray),
    );
  }
}

class _AvatarInvitado extends StatelessWidget {
  const _AvatarInvitado();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.reservePrimary900,
      child: const Icon(Icons.person, color: AppColors.white, size: 36),
    );
  }
}
