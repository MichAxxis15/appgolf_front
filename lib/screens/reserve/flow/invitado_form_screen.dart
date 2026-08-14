import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/invitado.dart';

// TODO: obtener el precio real del pase desde el backend.
const double precioPase = 200.0;

/// Formulario de registro de invitado (Pantalla B del paso 3).
///
/// Se abre con `Navigator.push<Invitado>` desde el paso 3 y, al registrar,
/// hace `pop` devolviendo el [Invitado] creado. No toca el backend.
class InvitadoFormScreen extends StatefulWidget {
  const InvitadoFormScreen({super.key});

  @override
  State<InvitadoFormScreen> createState() => _InvitadoFormScreenState();
}

class _InvitadoFormScreenState extends State<InvitadoFormScreen> {
  final _nombreController = TextEditingController();
  final _apellidoPaternoController = TextEditingController();
  final _apellidoMaternoController = TextEditingController();
  FormaPagoPase _formaPago = FormaPagoPase.pase;
  String? _error;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoPaternoController.dispose();
    _apellidoMaternoController.dispose();
    super.dispose();
  }

  void _registrar() {
    final nombre = _nombreController.text.trim();
    final apellidoPaterno = _apellidoPaternoController.text.trim();

    if (nombre.isEmpty || apellidoPaterno.isEmpty) {
      setState(() => _error = 'Nombre y apellido paterno son obligatorios.');
      return;
    }

    final invitado = Invitado(
      nombre: nombre,
      apellidoPaterno: apellidoPaterno,
      apellidoMaterno: _apellidoMaternoController.text.trim(),
      formaPagoPase: _formaPago,
      costoPase: _formaPago == FormaPagoPase.tarjeta ? precioPase : 0,
    );

    Navigator.pop(context, invitado);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.reserveBackground,
      appBar: AppBar(
        backgroundColor: AppColors.reserveBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.reserveProgressGreen),
        title: Text(
          'Agregar invitado',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              const _FieldLabel('Nombre'),
              _NombreField(controller: _nombreController, hint: 'Nombre'),
              const SizedBox(height: 16),
              const _FieldLabel('Apellido paterno'),
              _NombreField(controller: _apellidoPaternoController, hint: 'Apellido paterno'),
              const SizedBox(height: 16),
              const _FieldLabel('Apellido materno (opcional)'),
              _NombreField(controller: _apellidoMaternoController, hint: 'Apellido materno'),
              const SizedBox(height: 24),
              const _FieldLabel('Forma de pago del pase'),
              const SizedBox(height: 8),
              _OpcionPago(
                label: 'Con pase',
                subtitulo: 'Sin costo',
                seleccionado: _formaPago == FormaPagoPase.pase,
                onTap: () => setState(() => _formaPago = FormaPagoPase.pase),
              ),
              const SizedBox(height: 10),
              _OpcionPago(
                label: 'Con tarjeta',
                subtitulo: '\$${precioPase.toStringAsFixed(2)}',
                seleccionado: _formaPago == FormaPagoPase.tarjeta,
                onTap: () => setState(() => _formaPago = FormaPagoPase.tarjeta),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: const TextStyle(color: AppColors.red, fontSize: 14),
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _registrar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.reserveProgressGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text(
                    'Registrar',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.black),
    );
  }
}

class _NombreField extends StatelessWidget {
  const _NombreField({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.reserveNeutral200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontSize: 18, color: AppColors.black),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.mediumGray),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        ),
      ),
    );
  }
}

class _OpcionPago extends StatelessWidget {
  const _OpcionPago({
    required this.label,
    required this.subtitulo,
    required this.seleccionado,
    required this.onTap,
  });

  final String label;
  final String subtitulo;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: seleccionado ? AppColors.reserveClosePillBg : AppColors.reserveNeutral200,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: seleccionado ? AppColors.reserveProgressGreen : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              seleccionado ? Icons.radio_button_checked : Icons.radio_button_off,
              color: AppColors.reserveProgressGreen,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: AppColors.black),
              ),
            ),
            Text(
              subtitulo,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.reserveProgressGreen),
            ),
          ],
        ),
      ),
    );
  }
}
