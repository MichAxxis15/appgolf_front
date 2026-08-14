import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/invitado.dart';
import '../../models/reservacion_detalle.dart';
import '../../services/reservacion_service.dart';
import '../../utils/error_handler.dart';
import 'flow/reserva_flow_state.dart' show maxInvitados;
import 'flow/steps/step3_amigos_screen.dart' show Step3Content;

/// Modifica la lista de invitados de una reserva ya creada (RF Modificar),
/// reutilizando el gestor del wizard (`Step3Content`) fuera de su scaffold.
/// Solo reservas proshop no cobradas llegan aquí (lo filtra el botón que
/// abre esta pantalla); no hay cobro en esta capa.
class ModificarInvitadosScreen extends StatefulWidget {
  const ModificarInvitadosScreen({super.key, required this.detalleInicial});

  final ReservacionDetalle detalleInicial;

  @override
  State<ModificarInvitadosScreen> createState() => _ModificarInvitadosScreenState();
}

class _ModificarInvitadosScreenState extends State<ModificarInvitadosScreen> {
  final ReservacionService _service = ReservacionService();
  late List<Invitado?> _invitados;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _invitados = _aInvitados(widget.detalleInicial.invitados);
  }

  /// Convierte los invitados del detalle (con id/numeroSocio del backend) a
  /// la forma que edita `Step3Content`, rellenados con `null` hasta
  /// `maxInvitados`. `costoPase` no se conoce aquí (no se cobra en esta
  /// capa) y `Step3Content` no lo muestra, así que va en 0.
  List<Invitado?> _aInvitados(List<InvitadoDetalle> detalle) {
    final lista = detalle
        .map<Invitado?>((d) => Invitado(
              nombre: d.nombre,
              apellidoPaterno: d.apellidoPaterno,
              apellidoMaterno: d.apellidoMaterno,
              formaPagoPase: d.formaPagoPase,
              costoPase: 0,
            ))
        .toList();
    while (lista.length < maxInvitados) {
      lista.add(null);
    }
    return lista;
  }

  Future<void> _guardar() async {
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      final detalle = await _service.modificarInvitados(
        id: widget.detalleInicial.reservacion.id,
        invitados: _invitados
            .whereType<Invitado>()
            .map((i) => {
                  'nombre': i.nombre,
                  'apellidoPaterno': i.apellidoPaterno,
                  'apellidoMaterno': i.apellidoMaterno,
                  'formaPagoPase':
                      i.formaPagoPase == FormaPagoPase.pase ? 'pase' : 'tarjeta',
                })
            .toList(),
      );
      if (!mounted) return;
      Navigator.pop(context, detalle);
    } catch (e) {
      setState(() => _error = ErrorHandler.friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.reserveBackground,
      appBar: AppBar(
        backgroundColor: AppColors.reservePrimary900,
        foregroundColor: AppColors.white,
        title: Text('Modificar invitados', style: GoogleFonts.poppins(fontSize: 18)),
        actions: [
          IconButton(
            onPressed: _guardando ? null : _guardar,
            icon: _guardando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                  )
                : const Icon(Icons.check),
            tooltip: 'Guardar cambios',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Step3Content(
                  invitados: _invitados,
                  onInvitadosChanged: (invitados) => setState(() => _invitados = invitados),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
