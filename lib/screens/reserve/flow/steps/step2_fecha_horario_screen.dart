import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:golf_location/constants/app_colors.dart';

import '../../../../models/slot.dart';
import '../../../../services/disponibilidad_service.dart';
import '../../../../utils/error_handler.dart';
import '../reserva_flow_state.dart';
import '../reserva_step_scaffold.dart';
import '../reserva_step_types.dart';

Widget buildStep2FechaHorario(ReservaStepArgs args) {
  return ReservaStepScaffold(
    currentStep: args.currentStep,
    totalSteps: args.totalSteps,
    title: 'Selecciona fecha y horario',
    onBack: args.goBack,
    content: _Step2Content(state: args.state, goNext: args.goNext),
  );
}

DateTime _soloFecha(DateTime d) => DateTime(d.year, d.month, d.day);

class _Step2Content extends StatefulWidget {
  const _Step2Content({required this.state, required this.goNext});

  final ReservaFlowState state;
  final VoidCallback goNext;

  @override
  State<_Step2Content> createState() => _Step2ContentState();
}

class _Step2ContentState extends State<_Step2Content> {
  // Debe coincidir EXACTO con el margen del backend (inicioSlot <= ahora + 10min).
  static const int _margenReservaMinutos = 10;

  late DateTime _hoy;
  late DateTime _limite;
  late DateTime _focusedDay;
  DateTime? _selectedDay;

  // El future se guarda en estado y solo se recrea cuando cambia la fecha
  // (o al reintentar); nunca dentro de build, para no repetir la consulta
  // a DATUM en cada rebuild.
  Future<List<Slot>>? _horariosFuture;

  @override
  void initState() {
    super.initState();
    _hoy = _soloFecha(DateTime.now());
    _limite = _hoy.add(const Duration(days: 30));

    final fechaPrevia = widget.state.fecha;
    _selectedDay = fechaPrevia != null ? _soloFecha(fechaPrevia) : null;
    _focusedDay = _selectedDay ?? _hoy;

    if (_selectedDay != null) {
      _cargarHorarios(_selectedDay!);
    }
  }

  void _cargarHorarios(DateTime dia) {
    final actividad = widget.state.actividad;
    if (actividad == null) return;

    setState(() {
      _horariosFuture = DisponibilidadService().obtenerDisponibilidad(dia, actividad);
    });
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    final dia = _soloFecha(selectedDay);
    widget.state.fecha = dia;
    setState(() {
      _selectedDay = dia;
      _focusedDay = focusedDay;
    });
    _cargarHorarios(dia);
  }

  void _onSlotElegido(Slot slot) {
    widget.state.slot = slot;
    widget.goNext();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fecha de reserva',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black),
        ),
        const SizedBox(height: 10),
        TableCalendar<void>(
          firstDay: _hoy,
          lastDay: _limite,
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => _selectedDay != null && isSameDay(day, _selectedDay),
          onDaySelected: _onDaySelected,
          onPageChanged: (focusedDay) => _focusedDay = focusedDay,
          calendarFormat: CalendarFormat.month,
          availableGestures: AvailableGestures.horizontalSwipe,
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            leftChevronIcon: Icon(Icons.chevron_left, color: AppColors.reserveProgressGreen),
            rightChevronIcon: Icon(Icons.chevron_right, color: AppColors.reserveProgressGreen),
          ),
          calendarStyle: CalendarStyle(
            selectedDecoration: const BoxDecoration(
              color: AppColors.reserveProgressGreen,
              shape: BoxShape.circle,
            ),
            todayDecoration: BoxDecoration(
              color: AppColors.reserveProgressGreen.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            todayTextStyle: const TextStyle(color: AppColors.black),
            disabledTextStyle: const TextStyle(color: AppColors.lightGray),
            outsideDaysVisible: false,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Horarios',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black),
        ),
        const SizedBox(height: 10),
        Expanded(child: _buildHorarios()),
      ],
    );
  }

  Widget _buildHorarios() {
    if (_selectedDay == null) {
      return const Center(child: Text('Elige una fecha para ver los horarios.'));
    }

    return FutureBuilder<List<Slot>>(
      future: _horariosFuture,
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
                  onPressed: () => _cargarHorarios(_selectedDay!),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final slotsBrutos = snapshot.data!;
        if (slotsBrutos.isEmpty) {
          return const Center(child: Text('No hay horarios disponibles para esta fecha'));
        }

        // Un solo punto temporal por render: se evalúa una vez y se reusa
        // para filtrar todos los slots, en vez de leer DateTime.now() por chip.
        final ahora = DateTime.now();
        final slots = slotsBrutos.where((slot) => !_esSlotPasado(slot, ahora)).toList();

        if (slots.isEmpty) {
          return const Center(child: Text('Los horarios de hoy ya finalizaron'));
        }

        final grupos = _agruparPorLugar(slots);

        return ListView(
          children: grupos.entries
              .map((entry) => _GrupoLugar(
                    lugar: entry.key,
                    slots: entry.value,
                    slotSeleccionado: widget.state.slot,
                    onSlotTap: _onSlotElegido,
                  ))
              .toList(),
        );
      },
    );
  }

  /// Agrupa por "lugar": la última parte de `descripcion` tras el último
  /// "/", ej. "Campo de Golf / Hoyo 1" -> "Hoyo 1". Preserva el orden de
  /// aparición de los grupos.
  Map<String, List<Slot>> _agruparPorLugar(List<Slot> slots) {
    final grupos = <String, List<Slot>>{};
    for (final slot in slots) {
      final partes = slot.descripcion.split('/');
      final lugar = partes.last.trim();
      grupos.putIfAbsent(lugar, () => []).add(slot);
    }
    for (final lista in grupos.values) {
      lista.sort((a, b) => a.hora.compareTo(b.hora));
    }
    return grupos;
  }

  /// "Pasado" solo aplica al día de HOY. Compara el inicio del slot
  /// (fecha seleccionada + hora parseada) contra `ahora + margen`, mismo
  /// operador y margen que usa el backend para rechazar la reserva.
  bool _esSlotPasado(Slot slot, DateTime ahora) {
    if (_selectedDay == null || !isSameDay(_selectedDay!, _hoy)) return false;

    final partes = slot.hora.split(':');
    final inicioSlot = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
      int.parse(partes[0]),
      int.parse(partes[1]),
    );

    final limite = ahora.add(const Duration(minutes: _margenReservaMinutos));
    return !inicioSlot.isAfter(limite);
  }
}

class _GrupoLugar extends StatelessWidget {
  const _GrupoLugar({
    required this.lugar,
    required this.slots,
    required this.slotSeleccionado,
    required this.onSlotTap,
  });

  final String lugar;
  final List<Slot> slots;
  final Slot? slotSeleccionado;
  final void Function(Slot) onSlotTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lugar,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkGray),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: slots
                .map((slot) => _SlotChip(
                      slot: slot,
                      seleccionado: slotSeleccionado?.horaId == slot.horaId,
                      reservable: slot.disponible,
                      onTap: () => onSlotTap(slot),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.slot,
    required this.seleccionado,
    required this.reservable,
    required this.onTap,
  });

  final Slot slot;
  final bool seleccionado;
  final bool reservable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lugaresRestantes = slot.capacidad - slot.ocupados;
    final etiqueta = slot.capacidad > 1 ? '${slot.hora} · $lugaresRestantes lugares' : slot.hora;

    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: reservable ? AppColors.reserveProgressGreen : AppColors.lightGray,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            etiqueta,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: reservable ? AppColors.white : AppColors.darkGray,
            ),
          ),
          if (seleccionado) ...[
            const SizedBox(width: 8),
            const Icon(Icons.check_circle, color: AppColors.white, size: 18),
          ],
        ],
      ),
    );

    if (!reservable) {
      return IgnorePointer(child: chip);
    }

    return InkWell(borderRadius: BorderRadius.circular(10), onTap: onTap, child: chip);
  }
}
