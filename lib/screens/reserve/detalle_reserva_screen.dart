import 'dart:async';

import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/reservacion.dart';
import '../../models/reservacion_detalle.dart';
import '../../models/reserva_slot_detalle.dart';
import '../../services/reservacion_service.dart';
import '../../utils/error_handler.dart';
import 'flow/reserva_pasos_por_actividad.dart';
import 'modificar_invitados_screen.dart';

final _formatoFechaLarga = DateFormat('EEEE d \'de\' MMMM \'de\' y', 'es_MX');

/// Pantalla de solo lectura con el detalle de una reserva ya creada.
/// Consume GET /reservaciones/:id — no toca DATUM.
class DetalleReservaScreen extends StatefulWidget {
  const DetalleReservaScreen({
    super.key,
    required this.reservacionInicial,
    required this.onCancelar,
  });

  /// Reserva tal como la tenía la lista, para pintar de inmediato mientras
  /// se resuelve el detalle completo.
  final Reservacion reservacionInicial;

  /// Corre el diálogo de confirmación y la cancelación en el backend propio
  /// ya existentes en la lista; devuelve la reserva actualizada tal como la
  /// reportó el backend (puede quedar en CANCELACION_PENDIENTE, no
  /// necesariamente CANCELADA), o `null` si no se confirmó o falló.
  final Future<Reservacion?> Function() onCancelar;

  @override
  State<DetalleReservaScreen> createState() => _DetalleReservaScreenState();
}

class _DetalleReservaScreenState extends State<DetalleReservaScreen> {
  final ReservacionService _service = ReservacionService();
  late Future<ReservacionDetalle> _futureDetalle;
  late Reservacion _reservacionActual;
  bool _cancelando = false;

  /// Mientras la reserva esté en un estado no terminal (confirmándose o
  /// cancelándose en el backend), re-consulta cada [_pollInterval] hasta
  /// llegar a un estado terminal o hasta acumular [_pollTimeout] sin
  /// resolverse (evita pollear indefinidamente si el worker se atasca).
  static const _pollInterval = Duration(seconds: 4);
  static const _pollTimeout = Duration(minutes: 2);

  Timer? _pollTimer;
  DateTime? _pollDesde;

  @override
  void initState() {
    super.initState();
    _reservacionActual = widget.reservacionInicial;
    _cargarDetalle();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  bool _esEstadoNoTerminal(EstadoReserva estado) =>
      estado == EstadoReserva.pendienteSincronizacion ||
      estado == EstadoReserva.cancelacionPendiente;

  /// El poll debe seguir vivo mientras CUALQUIERA de los dos estados siga
  /// sin resolverse (unión, no intersección): una reserva puede quedar
  /// CONFIRMADA (estado terminal) mientras sus invitados siguen
  /// sincronizándose en background (estadoInvitados PENDIENTE). Si solo
  /// mirara `estado`, el poll se apagaría antes de ver la transición
  /// PENDIENTE→FALLIDOS y el aviso nunca aparecería sin refresco manual.
  bool _hayAlgoNoTerminal() =>
      _esEstadoNoTerminal(_reservacionActual.estado) ||
      _reservacionActual.estadoInvitados == EstadoInvitados.pendiente;

  void _cargarDetalle() {
    _pollTimer?.cancel();
    _pollDesde = null;
    _futureDetalle = _service.obtenerDetalle(_reservacionActual.id);
    _futureDetalle.then(_onDetalleResuelto, onError: (_) {});
  }

  void _onDetalleResuelto(ReservacionDetalle detalle) {
    if (!mounted) return;
    setState(() => _reservacionActual = detalle.reservacion);
    _programarSiguientePoll();
  }

  /// Único punto que arma el temporizador: siempre cancela cualquier
  /// temporizador previo antes de decidir si arma uno nuevo, así nunca
  /// quedan dos timers corriendo en paralelo (llamado tanto desde el ciclo
  /// de polling como desde refrescos manuales).
  void _programarSiguientePoll() {
    _pollTimer?.cancel();
    if (!_hayAlgoNoTerminal()) {
      _pollDesde = null;
      return;
    }
    _pollDesde ??= DateTime.now();
    if (DateTime.now().difference(_pollDesde!) >= _pollTimeout) {
      _pollDesde = null;
      return;
    }
    _pollTimer = Timer(_pollInterval, _ejecutarPoll);
  }

  void _ejecutarPoll() {
    _service
        .obtenerDetalle(_reservacionActual.id)
        .then(
          (detalle) {
            if (!mounted) return;
            setState(() {
              _reservacionActual = detalle.reservacion;
              // Future ya resuelto: evita que el FutureBuilder vuelva a mostrar
              // el spinner de carga completa en cada ciclo de polling.
              _futureDetalle = Future.value(detalle);
            });
            _programarSiguientePoll();
          },
          onError: (_) {
            if (!mounted) return;
            // Un fallo puntual de red no detiene el ciclo; el timeout total
            // sigue siendo el límite duro.
            _programarSiguientePoll();
          },
        );
  }

  Future<void> _refrescarManual() async {
    try {
      final detalle = await _service.obtenerDetalle(_reservacionActual.id);
      if (!mounted) return;
      setState(() {
        _reservacionActual = detalle.reservacion;
        _futureDetalle = Future.value(detalle);
      });
      _pollDesde = null;
      _programarSiguientePoll();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.friendlyMessage(e))),
        );
      }
    }
  }

  Future<void> _cancelar() async {
    setState(() => _cancelando = true);
    try {
      final reservaActualizada = await widget.onCancelar();
      if (!mounted) return;
      if (reservaActualizada != null) {
        setState(() => _reservacionActual = reservaActualizada);
        _programarSiguientePoll();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.friendlyMessage(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _cancelando = false);
      }
    }
  }

  /// Las 4 condiciones que también valida el backend — el front solo
  /// oculta el botón para no ofrecer una acción que fallaría.
  bool _puedeModificarInvitados() {
    final r = _reservacionActual;
    final estadoOk =
        r.estado == EstadoReserva.confirmada ||
        r.estado == EstadoReserva.pendienteSincronizacion;
    if (!estadoOk) return false;
    if (r.estadoPago != EstadoPago.pendiente) return false;
    if (!reservaPermiteInvitados(r.actividadId)) return false;
    return _faltaMasDeUnaHora(r);
  }

  bool _faltaMasDeUnaHora(Reservacion r) {
    final partes = r.hora.split(':');
    if (partes.length < 2) return false;
    final h = int.tryParse(partes[0]);
    final m = int.tryParse(partes[1]);
    if (h == null || m == null) return false;
    final inicio = DateTime(r.fecha.year, r.fecha.month, r.fecha.day, h, m);
    return inicio.isAfter(DateTime.now().add(const Duration(hours: 1)));
  }

  Future<void> _modificarInvitados(ReservacionDetalle detalle) async {
    final actualizado = await Navigator.push<ReservacionDetalle>(
      context,
      MaterialPageRoute(
        builder: (_) => ModificarInvitadosScreen(detalleInicial: detalle),
      ),
    );
    if (actualizado != null && mounted) {
      setState(() {
        _reservacionActual = actualizado.reservacion;
        _futureDetalle = Future.value(actualizado);
      });
    }
  }

  void _mostrarQrPlaceholder() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: AppColors.reserveBackground,
                border: Border.all(color: AppColors.reserveNeutral200),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.qr_code_2,
                size: 64,
                color: AppColors.reserveNeutral400,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'El código QR de acceso estará disponible cuando se habilite '
              'la validación digital en el acceso.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.darkGray,
              ),
            ),
          ],
        ),
      ),
    );
    // TODO: QR real cuando exista la tabla AccesoQR en el backend
    // (token opaco de 256 bits, un solo uso). No generar aquí ningún
    // identificador provisional (id/folio) como contenido del QR.
  }

  void _compartir() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Compartir estará disponible próximamente.'),
      ),
    );
    // TODO: compartir depende del QR real (wa.me para invitados).
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.reserveBackground,
      body: SafeArea(
        child: Column(
          children: [
            _Encabezado(reservacion: _reservacionActual),
            Expanded(
              child: FutureBuilder<ReservacionDetalle>(
                future: _futureDetalle,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 48,
                              color: AppColors.reserveNeutral400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ErrorHandler.friendlyMessage(snapshot.error!),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: AppColors.darkGray,
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(_cargarDetalle),
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final detalle = snapshot.data!;
                  return RefreshIndicator(
                    onRefresh: _refrescarManual,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TarjetaPrincipal(
                            reservacion: _reservacionActual,
                            onQrTap: _mostrarQrPlaceholder,
                          ),
                          if (detalle.slot != null) ...[
                            const SizedBox(height: 16),
                            _TituloSeccion('Horario'),
                            _FilaSlot(slot: detalle.slot!),
                          ],
                          const SizedBox(height: 16),
                          if (_reservacionActual.estadoInvitados ==
                              EstadoInvitados.fallidos) ...[
                            const _AvisoInvitadosFallidos(),
                            const SizedBox(height: 16),
                          ],
                          if (detalle.invitados.isNotEmpty) ...[
                            _TituloSeccion('Invitados'),
                            for (final invitado in detalle.invitados)
                              _FilaInvitado(
                                invitado: invitado,
                                onCompartir: _compartir,
                              ),
                            const SizedBox(height: 16),
                          ],
                          if (detalle.productos.isNotEmpty) ...[
                            _TituloSeccion('Equipo y accesorios'),
                            for (final producto in detalle.productos)
                              _FilaProducto(producto: producto),
                            const SizedBox(height: 16),
                          ],
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_puedeModificarInvitados())
                                Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        _modificarInvitados(detalle),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: AppColors.reserveProgressGreen,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Text(
                                      'Modificar invitados',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.reserveProgressGreen,
                                      ),
                                    ),
                                  ),
                                ),
                              if (_reservacionActual.estado !=
                                      EstadoReserva.cancelada &&
                                  _reservacionActual.estado !=
                                      EstadoReserva.cancelacionPendiente)
                                OutlinedButton(
                                  onPressed: _cancelando ? null : _cancelar,
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: AppColors.brown,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: _cancelando
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.brown,
                                          ),
                                        )
                                      : Text(
                                          'Cancelar reserva',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.brown,
                                          ),
                                        ),
                                ),
                              const SizedBox(width: 12),
                              InkWell(
                                onTap: () => Navigator.pop(context),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.reserveClosePillBg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 24,
                                    color: AppColors.reserveProgressGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.reservacion});

  final Reservacion reservacion;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      decoration: const BoxDecoration(
        color: AppColors.reservePrimary900,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.white),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  reservacion.titulo,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppColors.white,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(
                  Icons.notifications_none,
                  color: AppColors.white,
                ),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TarjetaPrincipal extends StatelessWidget {
  const _TarjetaPrincipal({required this.reservacion, required this.onQrTap});

  final Reservacion reservacion;
  final VoidCallback onQrTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  reservacion.titulo,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
              ),
              _SelloEstado(estado: reservacion.estado),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppColors.darkGray,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${_formatoFechaLarga.format(reservacion.fecha)} · ${reservacion.hora}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.darkGray,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: AppColors.darkGray,
              ),
              const SizedBox(width: 8),
              Text(
                reservacion.datumFolio != null
                    ? 'Folio ${reservacion.datumFolio}'
                    : 'Pendiente de confirmación',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.darkGray,
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: AppColors.reserveNeutral200),
          Row(
            children: [
              const Icon(
                Icons.place_outlined,
                size: 22,
                color: AppColors.reserveProgressGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reservacion.lugar.isNotEmpty
                      ? reservacion.lugar
                      : reservacion.titulo,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppColors.black,
                  ),
                ),
              ),
              InkWell(
                onTap: onQrTap,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.reserveProgressGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.qr_code_2, color: AppColors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        texto,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
      ),
    );
  }
}

/// Aviso visible cuando el backend agotó los reintentos de sincronización
/// de invitados con DATUM ([EstadoInvitados.fallidos]). No se muestra en
/// ningún otro estado: pendiente/sincronizados/sin invitados son flujo
/// normal, no requieren atención del usuario.
class _AvisoInvitadosFallidos extends StatelessWidget {
  const _AvisoInvitadosFallidos();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No se pudieron agregar los invitados a esta reserva.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaInvitado extends StatelessWidget {
  const _FilaInvitado({required this.invitado, required this.onCompartir});

  final InvitadoDetalle invitado;
  final VoidCallback onCompartir;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.reserveNeutral200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.person_outline,
              color: AppColors.reserveNeutral400,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invitado.nombreCompleto,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: AppColors.black,
                  ),
                ),
                Text(
                  invitado.numeroSocio != null
                      ? 'Socio ${invitado.numeroSocio}'
                      : 'Invitado',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.darkGray,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.ios_share,
              color: AppColors.reserveProgressGreen,
            ),
            onPressed: onCompartir,
          ),
        ],
      ),
    );
  }
}

class _FilaSlot extends StatelessWidget {
  const _FilaSlot({required this.slot});

  final ReservaSlotDetalle slot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule, size: 16, color: AppColors.darkGray),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  slot.datumHoraId != null
                      ? 'Horario DATUM ${slot.datumHoraId}'
                      : 'Horario pendiente de sincronización',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.darkGray,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.groups_outlined,
                size: 16,
                color: AppColors.darkGray,
              ),
              const SizedBox(width: 8),
              Text(
                'Capacidad ${slot.capacidad}'
                '${slot.estado != null ? ' · ${slot.estado}' : ''}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.darkGray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilaProducto extends StatelessWidget {
  const _FilaProducto({required this.producto});

  final ProductoDetalle producto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${producto.cantidad}x ${producto.producto.nombre}',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.black),
            ),
          ),
          Text(
            '\$${producto.subtotal.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.darkGray),
          ),
        ],
      ),
    );
  }
}

class _SelloEstado extends StatelessWidget {
  const _SelloEstado({required this.estado});

  final EstadoReserva estado;

  @override
  Widget build(BuildContext context) {
    late final String texto;
    late final Color color;
    switch (estado) {
      case EstadoReserva.confirmada:
        texto = 'Confirmada';
        color = AppColors.reserveProgressGreen;
        break;
      case EstadoReserva.pendienteSincronizacion:
        texto = 'Pendiente';
        color = AppColors.orange;
        break;
      case EstadoReserva.cancelada:
        texto = 'Cancelada';
        color = AppColors.red;
        break;
      case EstadoReserva.cancelacionPendiente:
        // Distinto a propósito de "Pendiente" (pendienteSincronizacion,
        // naranja): esa es una reserva confirmándose, esta es una
        // cancelación en curso — tono apagado gris, no naranja.
        texto = 'Cancelación pendiente';
        color = AppColors.mediumGray;
        break;
      case EstadoReserva.desconocido:
        texto = 'Desconocido';
        color = AppColors.mediumGray;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
