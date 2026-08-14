import 'dart:async';

import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/reservacion.dart';
import '../../models/user_session.dart';
import '../../services/reservacion_service.dart';
import '../../utils/error_handler.dart';
import '../../utils/route_observer.dart';
import 'detalle_reserva_screen.dart';

final _formatoFecha = DateFormat('d MMM y', 'es_MX');

/// Mapa de palabras clave -> asset de ícono, mismo criterio que el paso 1
/// del wizard (step1_actividad_screen.dart), pero buscado dentro del texto
/// libre de `actividad` (ej. "Campo de Golf / Hoyo 1") en vez de un id fijo.
const Map<String, String> _iconosPorPalabraClave = {
  'golf': 'assets/icons/reserve/golf_ball.png',
  'tenis': 'assets/icons/reserve/tennis_racquet.png',
  'padel': 'assets/icons/reserve/racket.png',
  'pádel': 'assets/icons/reserve/racket.png',
  'spa': 'assets/icons/reserve/lotus.png',
  'estétic': 'assets/icons/reserve/barber_scissors.png',
  'estetic': 'assets/icons/reserve/barber_scissors.png',
  'yoga': 'assets/icons/reserve/meditation.png',
  'lago': 'assets/icons/reserve/lake.png',
  'restaurante': 'assets/icons/reserve/lake.png',
};

String? _iconoParaActividad(String actividad) {
  final texto = actividad.toLowerCase();
  for (final entry in _iconosPorPalabraClave.entries) {
    if (texto.contains(entry.key)) return entry.value;
  }
  return null;
}

class MyReserveScreen extends StatefulWidget {
  const MyReserveScreen({super.key});

  @override
  State<MyReserveScreen> createState() => MyReserveScreenState();
}

class MyReserveScreenState extends State<MyReserveScreen> with RouteAware {
  final ReservacionService _service = ReservacionService();
  // TODO: el socioId vendrá del módulo de auth cuando esté listo.
  final UserSession _session = UserSession.dummy();

  late Future<List<Reservacion>> _futureReservas;
  List<Reservacion> _reservas = [];
  Set<String> _categoriasSeleccionadas = {};

  /// Ids de reservas con una cancelación en curso — controla el spinner
  /// por tarjeta y evita doble tap mientras se resuelve la llamada.
  final Set<String> _cancelandoIds = {};

  /// Mientras haya al menos una reserva visible en un estado no terminal
  /// (confirmándose o cancelándose en el backend), re-consulta la lista
  /// cada [_pollInterval] hasta que todas queden en estado terminal o hasta
  /// acumular [_pollTimeout] sin resolverse (evita pollear indefinidamente
  /// si el worker se atasca).
  static const _pollInterval = Duration(seconds: 5);
  static const _pollTimeout = Duration(minutes: 2);

  Timer? _pollTimer;
  DateTime? _pollDesde;

  @override
  void initState() {
    super.initState();
    _cargarReservas();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)! as PageRoute);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  /// Se dispara cuando una ruta apilada encima de esta (wizard, detalle)
  /// se cierra y esta pantalla vuelve a quedar visible. Sin esto, una
  /// instancia que ya existía (ej. la del tab de Reservaciones, viva dentro
  /// del IndexedStack de HomeScreen) mostraría datos obsoletos porque solo
  /// recargaba en `initState`.
  @override
  void didPopNext() => _cargarReservas();

  /// Recarga pública para disparar desde fuera (ej. HomeScreen al activar
  /// este tab), caso que didPopNext no cubre porque cambiar de tab en el
  /// IndexedStack no es un evento de ruta.
  void recargar() => _cargarReservas();

  void _cargarReservas() {
    _pollTimer?.cancel();
    _pollDesde = null;
    _futureReservas = _service.obtenerReservas(_session.socioId).then((
      reservas,
    ) {
      if (!mounted) return reservas;
      setState(() {
        _reservas = reservas;
        // Vacío = "Todo": sin filtro de actividad activo se muestran todas.
        _categoriasSeleccionadas = {};
      });
      _programarSiguientePoll();
      return reservas;
    });
  }

  bool _esEstadoNoTerminal(EstadoReserva estado) =>
      estado == EstadoReserva.pendienteSincronizacion ||
      estado == EstadoReserva.cancelacionPendiente;

  /// Unión, no intersección: una reserva individual sigue "no terminal"
  /// para efectos de polling si su EstadoReserva no ha resuelto O si sus
  /// invitados siguen PENDIENTE de sincronizar — puede quedar CONFIRMADA
  /// (estado terminal) mientras estadoInvitados sigue en background, y hay
  /// que seguir polleando hasta ver PENDIENTE→FALLIDOS/SINCRONIZADOS.
  bool _esReservaNoTerminal(Reservacion r) =>
      _esEstadoNoTerminal(r.estado) ||
      r.estadoInvitados == EstadoInvitados.pendiente;

  bool get _hayReservasNoTerminales =>
      _reservas.any(_esReservaNoTerminal);

  /// Único punto que arma el temporizador: siempre cancela cualquier
  /// temporizador previo antes de decidir si arma uno nuevo, así nunca
  /// quedan dos timers corriendo en paralelo sin importar si lo dispara
  /// una carga completa, un poll o didPopNext/recargar().
  void _programarSiguientePoll() {
    _pollTimer?.cancel();
    if (!_hayReservasNoTerminales) {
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
        .obtenerReservas(_session.socioId)
        .then(
          (reservas) {
            if (!mounted) return;
            // Actualiza solo la lista, sin tocar _futureReservas ni el filtro
            // activo: evita que el FutureBuilder vuelva a mostrar el spinner de
            // carga completa y evita perder la selección de filtro del usuario
            // en cada ciclo de polling.
            setState(() => _reservas = reservas);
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

  /// Alterna una categoría de actividad: si ya estaba activa la quita
  /// (si era la última, el set queda vacío y equivale a "Todo"); si no
  /// estaba activa la agrega.
  void _alternarCategoria(String categoria) {
    setState(() {
      if (!_categoriasSeleccionadas.remove(categoria)) {
        _categoriasSeleccionadas.add(categoria);
      }
    });
  }

  /// "Todo" no es un filtro removible: deselecciona cualquier actividad
  /// activa y vuelve al estado por defecto (todas las reservas visibles).
  void _seleccionarTodo() {
    setState(() => _categoriasSeleccionadas.clear());
  }

  /// Muestra el diálogo de confirmación y, si se acepta, cancela la reserva
  /// en el backend propio (no toca DATUM). Devuelve la reserva actualizada
  /// tal como la reportó el backend (puede quedar en CANCELACION_PENDIENTE,
  /// no necesariamente CANCELADA de inmediato), o `null` si el usuario no
  /// confirmó el diálogo. Si la llamada al servicio falla, la excepción se
  /// propaga — no se muestra el error aquí porque este método lo invoca
  /// tanto la tarjeta de esta pantalla como la de detalle (pantalla
  /// distinta, con su propio Scaffold/contexto); cada quien decide dónde
  /// mostrar el SnackBar para que sea visible en la pantalla correcta.
  Future<Reservacion?> _confirmarCancelacion(Reservacion reservacion) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cancelar reserva?'),
        content: Text(
          'Se cancelará "${reservacion.titulo}" del ${_formatoFecha.format(reservacion.fecha)} '
          'a las ${reservacion.hora}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return null;

    setState(() => _cancelandoIds.add(reservacion.id));
    try {
      final reservaActualizada = await _service.cancelarReserva(reservacion.id);
      setState(() {
        final index = _reservas.indexWhere((r) => r.id == reservacion.id);
        if (index != -1) {
          _reservas[index] = reservaActualizada;
        }
      });
      return reservaActualizada;
    } finally {
      if (mounted) {
        setState(() => _cancelandoIds.remove(reservacion.id));
      }
    }
  }

  /// Envoltura para la tarjeta de esta misma pantalla: si la cancelación
  /// falla, muestra el SnackBar aquí mismo (este Scaffold sí está visible).
  Future<Reservacion?> _cancelarDesdeLista(Reservacion reservacion) async {
    try {
      return await _confirmarCancelacion(reservacion);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.friendlyMessage(e))),
        );
      }
      return null;
    }
  }

  void _verDetalles(Reservacion reservacion) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleReservaScreen(
          reservacionInicial: reservacion,
          onCancelar: () => _confirmarCancelacion(reservacion),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriasDisponibles = _reservas
        .map((r) => r.titulo)
        .toSet()
        .toList();
    // Set vacío == "Todo": sin filtro de actividad activo se muestran todas.
    final reservasFiltradas = _categoriasSeleccionadas.isEmpty
        ? _reservas
        : _reservas
              .where((r) => _categoriasSeleccionadas.contains(r.titulo))
              .toList();

    return Scaffold(
      backgroundColor: AppColors.reserveBackground,
      floatingActionButton: FloatingActionButton(
        heroTag: 'nueva-reserva',
        backgroundColor: AppColors.reserveProgressGreen,
        onPressed: () => Navigator.pushNamed(context, '/reserva/nueva'),
        child: const Icon(Icons.add, color: AppColors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _Encabezado(),
            if (categoriasDisponibles.isNotEmpty)
              _FiltrosActividad(
                categoriasDisponibles: categoriasDisponibles,
                categoriasSeleccionadas: _categoriasSeleccionadas,
                onSeleccionarTodo: _seleccionarTodo,
                onAlternarCategoria: _alternarCategoria,
              ),
            Expanded(
              child: FutureBuilder<List<Reservacion>>(
                future: _futureReservas,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _Mensaje(
                      icono: Icons.error_outline,
                      texto: ErrorHandler.friendlyMessage(snapshot.error!),
                      accion: TextButton(
                        onPressed: () => setState(_cargarReservas),
                        child: const Text('Reintentar'),
                      ),
                    );
                  }
                  if (_reservas.isEmpty) {
                    return const _Mensaje(
                      icono: Icons.event_busy,
                      texto: 'Todavía no tienes reservaciones.',
                    );
                  }
                  if (reservasFiltradas.isEmpty) {
                    return const _Mensaje(
                      icono: Icons.filter_alt_off_outlined,
                      texto: 'No hay reservas para este filtro.',
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: reservasFiltradas.length,
                    itemBuilder: (context, index) {
                      return _TarjetaReserva(
                        reservacion: reservasFiltradas[index],
                        cancelando: _cancelandoIds.contains(
                          reservasFiltradas[index].id,
                        ),
                        onCancelar: () =>
                            _cancelarDesdeLista(reservasFiltradas[index]),
                        onDetalles: () =>
                            _verDetalles(reservasFiltradas[index]),
                      );
                    },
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

class _Mensaje extends StatelessWidget {
  const _Mensaje({required this.icono, required this.texto, this.accion});

  final IconData icono;
  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 48, color: AppColors.reserveNeutral400),
            const SizedBox(height: 12),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.darkGray,
              ),
            ),
            if (accion != null) accion!,
          ],
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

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
          // Reserva el espacio de CustomTopBar (60, superpuesto por
          // HomeScreen sobre toda la pantalla) para que sus íconos de
          // menú/ayuda/campana no se encimen con los de este encabezado.
          const SizedBox(height: 60),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Reservaciones',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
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

class _FiltrosActividad extends StatelessWidget {
  const _FiltrosActividad({
    required this.categoriasDisponibles,
    required this.categoriasSeleccionadas,
    required this.onSeleccionarTodo,
    required this.onAlternarCategoria,
  });

  final List<String> categoriasDisponibles;
  final Set<String> categoriasSeleccionadas;
  final VoidCallback onSeleccionarTodo;
  final void Function(String categoria) onAlternarCategoria;

  void _abrirMenuFiltros(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _MenuFiltrosActividad(
        categoriasDisponibles: categoriasDisponibles,
        categoriasSeleccionadas: categoriasSeleccionadas,
        onAlternarCategoria: onAlternarCategoria,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esTodo = categoriasSeleccionadas.isEmpty;
    final conteoActivos = categoriasSeleccionadas.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _ChipFiltro(texto: 'Todo', activo: esTodo, onTap: onSeleccionarTodo),
          const Spacer(),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.tune,
                  color: AppColors.reserveProgressGreen,
                ),
                onPressed: () => _abrirMenuFiltros(context),
              ),
              if (conteoActivos > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.reserveProgressGreen,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$conteoActivos',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// El chip "Todo" es el único que queda en la barra: nunca tiene X, siempre
/// está disponible para volver al estado por defecto (sin filtro).
class _ChipFiltro extends StatelessWidget {
  const _ChipFiltro({
    required this.texto,
    required this.activo,
    required this.onTap,
  });

  final String texto;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: activo
              ? AppColors.reserveProgressGreen
              : AppColors.reserveNeutral200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          texto,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: activo ? FontWeight.w600 : FontWeight.normal,
            color: activo ? AppColors.white : AppColors.darkGray,
          ),
        ),
      ),
    );
  }
}

/// Contenido del bottom sheet de filtros: una actividad por checkbox,
/// multi-select. Mantiene una copia local para reflejar el check
/// inmediatamente y delega a [onAlternarCategoria] la fuente de verdad
/// (el estado de _MyReserveScreenState), así la lista detrás del sheet
/// también se actualiza en vivo.
class _MenuFiltrosActividad extends StatefulWidget {
  const _MenuFiltrosActividad({
    required this.categoriasDisponibles,
    required this.categoriasSeleccionadas,
    required this.onAlternarCategoria,
  });

  final List<String> categoriasDisponibles;
  final Set<String> categoriasSeleccionadas;
  final void Function(String categoria) onAlternarCategoria;

  @override
  State<_MenuFiltrosActividad> createState() => _MenuFiltrosActividadState();
}

class _MenuFiltrosActividadState extends State<_MenuFiltrosActividad> {
  late Set<String> _seleccionadas;

  @override
  void initState() {
    super.initState();
    _seleccionadas = Set.of(widget.categoriasSeleccionadas);
  }

  void _alternar(String categoria) {
    setState(() {
      if (!_seleccionadas.remove(categoria)) {
        _seleccionadas.add(categoria);
      }
    });
    widget.onAlternarCategoria(categoria);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filtrar por actividad',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 4),
            for (final categoria in widget.categoriasDisponibles)
              CheckboxListTile(
                value: _seleccionadas.contains(categoria),
                onChanged: (_) => _alternar(categoria),
                title: Text(
                  categoria,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.black,
                  ),
                ),
                activeColor: AppColors.reserveProgressGreen,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaReserva extends StatelessWidget {
  const _TarjetaReserva({
    required this.reservacion,
    required this.cancelando,
    required this.onCancelar,
    required this.onDetalles,
  });

  final Reservacion reservacion;

  /// La cancelación de esta reserva está en curso — deshabilita el botón
  /// y muestra un spinner en vez de doble-cancelar por un segundo tap.
  final bool cancelando;
  final Future<Reservacion?> Function() onCancelar;
  final VoidCallback onDetalles;

  @override
  Widget build(BuildContext context) {
    final asset = _iconoParaActividad(reservacion.actividad);
    final yaNoCancelable =
        reservacion.estado == EstadoReserva.cancelada ||
        reservacion.estado == EstadoReserva.cancelacionPendiente;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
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
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppColors.black,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatoFecha.format(reservacion.fecha),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.black,
                    ),
                  ),
                  Text(
                    reservacion.hora,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.darkGray,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _SelloEstado(estado: reservacion.estado),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reservacion.titulo,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                    if (reservacion.lugar.isNotEmpty)
                      Text(
                        reservacion.lugar,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.darkGray,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.lightGray)),
                ),
                padding: const EdgeInsets.only(left: 8),
                child: asset != null
                    ? Image.asset(
                        asset,
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                      )
                    : const Icon(
                        Icons.event_available_outlined,
                        size: 32,
                        color: AppColors.reserveNeutral400,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton(
                onPressed: (yaNoCancelable || cancelando) ? null : onCancelar,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.brown),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: cancelando
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.brown,
                        ),
                      )
                    : Text(
                        'Cancelar',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brown,
                        ),
                      ),
              ),
              ElevatedButton(
                onPressed: onDetalles,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.reserveProgressGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Detalles',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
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
    late final IconData icono;
    late final Color color;
    switch (estado) {
      case EstadoReserva.confirmada:
        icono = Icons.verified;
        color = AppColors.reserveProgressGreen;
        break;
      case EstadoReserva.pendienteSincronizacion:
        icono = Icons.sync;
        color = AppColors.orange;
        break;
      case EstadoReserva.cancelada:
        icono = Icons.cancel;
        color = AppColors.red;
        break;
      case EstadoReserva.cancelacionPendiente:
        // Deliberadamente distinto de pendienteSincronizacion (naranja +
        // sync, "naciendo"): esto es "muriendo" — tono apagado gris y un
        // ícono de reloj de arena en vez de flechas de sincronización.
        icono = Icons.hourglass_bottom;
        color = AppColors.mediumGray;
        break;
      case EstadoReserva.desconocido:
        icono = Icons.help_outline;
        color = AppColors.mediumGray;
        break;
    }
    return Icon(icono, size: 20, color: color);
  }
}
