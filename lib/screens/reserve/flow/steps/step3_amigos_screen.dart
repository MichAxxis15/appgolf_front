import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';

import '../../../../models/invitado.dart';
import '../../../../models/user_session.dart';
import '../invitado_form_screen.dart';
import '../reserva_step_scaffold.dart';
import '../reserva_step_types.dart';

Widget buildStep3Amigos(ReservaStepArgs args) {
  return ReservaStepScaffold(
    currentStep: args.currentStep,
    totalSteps: args.totalSteps,
    title: 'Amigos',
    onNext: args.goNext,
    onBack: args.goBack,
    content: Step3Content(
      invitados: args.state.invitados,
      onInvitadosChanged: (invitados) => args.state.invitados = invitados,
    ),
  );
}

/// Gestor de invitados desacoplado del wizard: solo lista + callback. Se
/// reutiliza tal cual fuera del wizard (ej. `ModificarInvitadosScreen`),
/// embebido en su propio `Scaffold` sin `ReservaStepScaffold`.
class Step3Content extends StatefulWidget {
  const Step3Content({super.key, required this.invitados, required this.onInvitadosChanged});

  final List<Invitado?> invitados;
  final ValueChanged<List<Invitado?>> onInvitadosChanged;

  @override
  State<Step3Content> createState() => _Step3ContentState();
}

class _Step3ContentState extends State<Step3Content> {
  Future<void> _agregarInvitado() async {
    final invitado = await Navigator.push<Invitado>(
      context,
      MaterialPageRoute(builder: (_) => const InvitadoFormScreen()),
    );
    if (invitado == null) return;

    final primerHueco = widget.invitados.indexOf(null);
    if (primerHueco == -1) return; // ya está lleno

    setState(() {
      widget.invitados[primerHueco] = invitado;
      widget.onInvitadosChanged(widget.invitados);
    });
  }

  void _eliminarInvitado(int index) {
    setState(() {
      // Compacta la lista para que los invitados restantes suban y las
      // filas vacías queden siempre al final.
      final invitados = widget.invitados;
      invitados.removeAt(index);
      invitados.add(null);
      widget.onInvitadosChanged(invitados);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Placeholder hasta que el módulo de auth exponga el socio logueado real.
    final nombrePropietario = UserSession.dummy().nombre;
    final invitados = widget.invitados;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            invitados.length,
            (index) => _AvatarIndicador(activo: invitados[index] != null),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Busque el nombre del socio o miembro y/o agregue invitados a la reserva',
          textAlign: TextAlign.justify,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black),
        ),
        const SizedBox(height: 16),
        Container(
          height: 45,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.reserveNeutral200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            nombrePropietario,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: invitados.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final invitado = invitados[index];
              return invitado == null
                  ? _FilaVacia(onAgregar: _agregarInvitado)
                  : _FilaInvitado(invitado: invitado, onEliminar: () => _eliminarInvitado(index));
            },
          ),
        ),
      ],
    );
  }
}

class _AvatarIndicador extends StatelessWidget {
  const _AvatarIndicador({required this.activo});

  final bool activo;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 30,
      backgroundColor: activo
          ? AppColors.reservePrimary900
          : AppColors.reservePrimary900.withValues(alpha: 0.3),
    );
  }
}

class _FilaVacia extends StatelessWidget {
  const _FilaVacia({required this.onAgregar});

  final VoidCallback onAgregar;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.reserveNeutral200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Agregar invitado',
              style: TextStyle(fontSize: 16, color: AppColors.mediumGray),
            ),
          ),
          InkWell(
            onTap: onAgregar,
            child: const Icon(Icons.person_add_alt, size: 20, color: AppColors.reserveProgressGreen),
          ),
        ],
      ),
    );
  }
}

class _FilaInvitado extends StatelessWidget {
  const _FilaInvitado({required this.invitado, required this.onEliminar});

  final Invitado invitado;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    final detallePago = invitado.formaPagoPase == FormaPagoPase.pase ? 'con pase' : 'con tarjeta';

    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.reserveNeutral200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${invitado.nombreCompleto} · $detallePago',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black),
            ),
          ),
          InkWell(
            onTap: onEliminar,
            child: const Icon(Icons.delete_outline, size: 20, color: AppColors.reserveProgressGreen),
          ),
        ],
      ),
    );
  }
}
