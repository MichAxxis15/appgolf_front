import 'dart:async';

import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../models/metodo_pago.dart';
import '../../../../models/reservacion.dart';
import '../reserva_flow_state.dart';
import '../reserva_step_types.dart';

final _formatoFecha = DateFormat('EEEE d MMMM y', 'es_MX');

const String _folioPendiente = 'Pendiente de confirmación';

/// Paso 8 — confirmación con QR. Broche final del wizard: no tiene
/// progress bar ni flechas de navegación (ReservaStepScaffold no aplica
/// aquí, es una pantalla de cierre, no un paso editable).
///
/// La reserva ya se creó al pagar (paso 7 -> modal de pago); este paso
/// solo LEE el resultado desde `state.reservaCreada` — nunca vuelve a
/// crear nada ni lee del `state` capturado por el usuario (actividad,
/// fecha, invitados sueltos, etc.). Si `reservaCreada` es null, algo
/// falló antes de llegar aquí — se muestra un estado de error honesto,
/// nunca una confirmación fantasma.
Widget buildStep8Confirmacion(ReservaStepArgs args) {
  return _Step8Confirmacion(state: args.state);
}

class _Step8Confirmacion extends StatefulWidget {
  const _Step8Confirmacion({required this.state});

  final ReservaFlowState state;

  @override
  State<_Step8Confirmacion> createState() => _Step8ConfirmacionState();
}

class _Step8ConfirmacionState extends State<_Step8Confirmacion> {
  Timer? _timer;
  bool _mostrarEncabezado = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      setState(() => _mostrarEncabezado = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _aceptar() {
    // No se crea una ruta '/reserve' nueva: se cierra el wizard entero
    // (una sola ruta) para volver a la instancia de MyReserveScreen que lo
    // abrió. Esa instancia se refresca sola vía RouteAware.didPopNext.
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final detalle = widget.state.reservaCreada;
    if (detalle == null) {
      return _EstadoErrorSinReserva(onCerrar: _aceptar);
    }

    final reservacion = detalle.reservacion;
    final invitados = detalle.invitados;

    return Scaffold(
      backgroundColor: AppColors.reserveBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              child: AnimatedOpacity(
                opacity: _mostrarEncabezado ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: _mostrarEncabezado
                    ? const _EncabezadoExito()
                    : const SizedBox(width: double.infinity),
              ),
            ),
            const SizedBox(height: 16),
            _TarjetaDatosReserva(
              reservacion: reservacion,
              numeroPersonas: 1 + invitados.length,
            ),
            const SizedBox(height: 16),
            // TODO(diseño): estado "generándose" no existe en Figma aún,
            // validar con el club — el QR real llega cuando DATUM
            // sincroniza la reserva (codigoQr nace en null).
            _TarjetaQr(
              titulo: 'QR de la reserva',
              etiqueta: 'Confirmada',
              codigoQr: reservacion.codigoQr,
            ),
            for (final invitado in invitados) ...[
              const SizedBox(height: 16),
              _TarjetaQr(
                titulo: invitado.nombreCompleto,
                etiqueta: 'Invitado',
                // El backend todavía no manda un código individual por
                // invitado (InvitadoDetalle no trae `codigoQr`) — siempre
                // "generándose" hasta que ese campo exista.
                codigoQr: null,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _aceptar,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.reserveProgressGreen,
                foregroundColor: AppColors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Aceptar',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado honesto cuando se llega al paso 8 sin `reservaCreada` — no
/// debería ocurrir en el flujo normal (el pago siempre la deja guardada
/// antes de llamar `goNext`), pero si ocurre, no se finge una reserva
/// exitosa.
class _EstadoErrorSinReserva extends StatelessWidget {
  const _EstadoErrorSinReserva({required this.onCerrar});

  final VoidCallback onCerrar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.reserveBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.red),
              const SizedBox(height: 16),
              Text(
                'No encontramos tu reserva',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Algo salió mal antes de llegar aquí. Vuelve a intentar la '
                'reserva desde el inicio.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: AppColors.darkGray),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onCerrar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.reserveProgressGreen,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Cerrar',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EncabezadoExito extends StatelessWidget {
  const _EncabezadoExito();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.reserveProgressGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: AppColors.white, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            '¡Reserva confirmada!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tu reservación se realizó con éxito. Te enviamos los detalles a '
            'tu correo.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.darkGray,
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaDatosReserva extends StatelessWidget {
  const _TarjetaDatosReserva({
    required this.reservacion,
    required this.numeroPersonas,
  });

  final Reservacion reservacion;
  final int numeroPersonas;

  String _textoEstadoPago() {
    switch (reservacion.estadoPago) {
      case EstadoPago.pagado:
        return 'Pagado';
      case EstadoPago.pendiente:
        return reservacion.metodoPago == MetodoPago.proshop
            ? 'Pago pendiente en sitio (Proshop)'
            : 'Pago pendiente';
      case EstadoPago.fallido:
        return 'Pago fallido';
      case EstadoPago.desconocido:
      case null:
        return 'Estado de pago desconocido';
    }
  }

  @override
  Widget build(BuildContext context) {
    final folio = reservacion.datumFolio ?? _folioPendiente;
    final actividadLugar = reservacion.lugar.isNotEmpty
        ? '${reservacion.titulo} · ${reservacion.lugar}'
        : reservacion.titulo;
    final fecha = _formatoFecha.format(reservacion.fecha);
    final hora = reservacion.hora;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Número de Reserva #$folio',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.reserveNeutral400,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            actividadLugar,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 6),
          _FilaDato(icono: Icons.calendar_today_outlined, texto: fecha),
          const SizedBox(height: 4),
          _FilaDato(icono: Icons.schedule_outlined, texto: hora),
          const SizedBox(height: 4),
          _FilaDato(
            icono: Icons.people_outline,
            texto: '$numeroPersonas persona${numeroPersonas == 1 ? '' : 's'}',
          ),
          const SizedBox(height: 4),
          _FilaDato(icono: Icons.payments_outlined, texto: _textoEstadoPago()),
        ],
      ),
    );
  }
}

class _FilaDato extends StatelessWidget {
  const _FilaDato({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 18, color: AppColors.reserveProgressGreen),
        const SizedBox(width: 8),
        Text(
          texto,
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.black),
        ),
      ],
    );
  }
}

class _TarjetaQr extends StatelessWidget {
  const _TarjetaQr({
    required this.titulo,
    required this.etiqueta,
    required this.codigoQr,
  });

  final String titulo;
  final String etiqueta;
  final String? codigoQr;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 16),
          codigoQr == null
              ? const _QrGenerandose()
              : QrImageView(
                  data: codigoQr!,
                  size: 220,
                  backgroundColor: AppColors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.black,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.black,
                  ),
                ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.reserveClosePillBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              etiqueta,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.reserveProgressGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado transitorio mientras DATUM aún no genera el código real —
/// nunca se muestra como error, se lee como "va a aparecer pronto".
class _QrGenerandose extends StatelessWidget {
  const _QrGenerandose();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.reserveProgressGreen,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tu código se está generando',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Aparecerá aquí en cuanto se sincronice tu reserva',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.reserveNeutral400),
          ),
        ],
      ),
    );
  }
}
