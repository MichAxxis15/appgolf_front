import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/invitado.dart';
import '../../../models/metodo_pago.dart';
import '../../../services/reservacion_service.dart';
import '../../../utils/error_handler.dart';
import 'reserva_flow_state.dart';
import 'reserva_step.dart';

/// Abre el modal de pago (bottom-sheet) sobre [context], con el mismo
/// patrón ya usado en el proyecto (`detalle_reserva_screen.dart`,
/// `my_reserve_screen.dart`): fondo blanco y esquinas superiores
/// redondeadas.
///
/// Al pagar con éxito, guarda el [ReservacionDetalle] resultante en
/// `state.reservaCreada`, cierra el modal y llama [goNext] para avanzar
/// al paso de confirmación — en ese orden: primero el pop del modal,
/// luego el avance del wizard, para no mezclarlos.
Future<void> mostrarModalDePago({
  required BuildContext context,
  required ReservaFlowState state,
  required List<ReservaStep> activeSteps,
  required VoidCallback goNext,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => _PagoModalContent(
      state: state,
      activeSteps: activeSteps,
      goNext: goNext,
    ),
  );
}

class _MetodoPagoOpcion {
  const _MetodoPagoOpcion(this.metodo, this.titulo, this.subtitulo, this.icono);

  final MetodoPago metodo;
  final String titulo;
  final String subtitulo;
  final IconData icono;
}

// Tarjetas simuladas con números claramente ficticios (los mismos que
// usan las pasarelas de prueba de la industria) — no son datos reales de
// nadie. No hay "Agregar método de pago": el front no captura datos de
// tarjeta, fuera de alcance.
const List<_MetodoPagoOpcion> _opciones = [
  _MetodoPagoOpcion(
    MetodoPago.mastercard,
    'Mastercard',
    '•••• •••• •••• 4444 (tarjeta de prueba)',
    Icons.credit_card,
  ),
  _MetodoPagoOpcion(
    MetodoPago.visa,
    'Visa',
    '•••• •••• •••• 1111 (tarjeta de prueba)',
    Icons.credit_card,
  ),
  _MetodoPagoOpcion(
    MetodoPago.proshop,
    'Proshop',
    'Pagar en proshop / pago en sitio',
    Icons.storefront_outlined,
  ),
];

class _PagoModalContent extends StatefulWidget {
  const _PagoModalContent({
    required this.state,
    required this.activeSteps,
    required this.goNext,
  });

  final ReservaFlowState state;
  final List<ReservaStep> activeSteps;
  final VoidCallback goNext;

  @override
  State<_PagoModalContent> createState() => _PagoModalContentState();
}

class _PagoModalContentState extends State<_PagoModalContent> {
  final ReservacionService _service = ReservacionService();

  MetodoPago? _seleccionado;
  bool _pagando = false;
  String? _error;

  /// Réplica exacta de cómo el paso 8 armaba `crear()` hoy (mismos
  /// campos, mismo filtrado por pasos activos), agregando `metodoPago`.
  Future<void> _pagar() async {
    final metodo = _seleccionado;
    final state = widget.state;
    final slot = state.slot;
    final fecha = state.fecha;
    final actividadId = state.actividad;
    if (metodo == null || slot == null || fecha == null || actividadId == null) return;

    setState(() {
      _pagando = true;
      _error = null;
    });
    try {
      final detalle = await _service.crear(
        datumHoraId: slot.horaId,
        fecha: fecha,
        hora: slot.hora,
        actividad: slot.descripcion,
        actividadId: actividadId,
        idempotencyKey: state.idempotencyKey,
        metodoPago: metodo.valorBackend,
        invitados: state.invitadosActivos(widget.activeSteps)
            .map((i) => {
                  'nombre': i.nombre,
                  'apellidoPaterno': i.apellidoPaterno,
                  'apellidoMaterno': i.apellidoMaterno,
                  'formaPagoPase':
                      i.formaPagoPase == FormaPagoPase.pase ? 'pase' : 'tarjeta',
                })
            .toList(),
        productos: state.productosActivos(widget.activeSteps)
            .map((p) => {'productoId': p.producto.id, 'cantidad': p.cantidad})
            .toList(),
      );
      state.reservaCreada = detalle;
      if (!mounted) return;
      Navigator.pop(context);
      widget.goNext();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pagando = false;
        _error = ErrorHandler.friendlyMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Método de pago',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 16),
            for (final opcion in _opciones) ...[
              _FilaMetodoPago(
                opcion: opcion,
                seleccionado: _seleccionado == opcion.metodo,
                onTap: _pagando
                    ? null
                    : () => setState(() => _seleccionado = opcion.metodo),
              ),
              const SizedBox(height: 12),
            ],
            if (_error != null) ...[
              Text(
                _error!,
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.red),
              ),
              const SizedBox(height: 12),
            ],
            if (_seleccionado != null)
              ElevatedButton(
                onPressed: _pagando ? null : _pagar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.reserveProgressGreen,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _pagando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                      )
                    : Text(
                        'Pagar',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilaMetodoPago extends StatelessWidget {
  const _FilaMetodoPago({required this.opcion, required this.seleccionado, required this.onTap});

  final _MetodoPagoOpcion opcion;
  final bool seleccionado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: seleccionado ? AppColors.reserveClosePillBg : AppColors.reserveNeutral200,
          borderRadius: BorderRadius.circular(10),
          border: seleccionado
              ? Border.all(color: AppColors.reserveProgressGreen, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(opcion.icono, color: AppColors.reserveProgressGreen),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    opcion.titulo,
                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.black),
                  ),
                  Text(
                    opcion.subtitulo,
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.darkGray),
                  ),
                ],
              ),
            ),
            if (seleccionado) const Icon(Icons.check_circle, color: AppColors.reserveProgressGreen),
          ],
        ),
      ),
    );
  }
}
