import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';

import '../models/area_reporte.dart';
import '../models/tipo_reporte.dart';
import '../services/reporte_service.dart';
import '../utils/error_handler.dart';
import '../widgets/custom_dialog.dart';

/// Formulario de Reportes (RF 2.1): quejas y sugerencias del socio.
/// Solo creación — sin lista/historial (decisión ya tomada). El socioId lo
/// resuelve el backend; el front nunca lo manda.
class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  final ReporteService _service = ReporteService();
  final TextEditingController _descripcionController = TextEditingController();

  TipoReporte _tipo = TipoReporte.queja;
  // Area requerida en este formulario (confirmado con Sen) — arranca en
  // null a propósito para forzar una elección consciente, a diferencia de
  // Tipo que sí tiene un default razonable (Queja/Sugerencia son las
  // únicas 2 opciones).
  AreaReporte? _area;
  bool _enviando = false;
  String? _error;
  bool _descripcionVacia = true;

  @override
  void initState() {
    super.initState();
    _descripcionController.addListener(() {
      final vacia = _descripcionController.text.trim().isEmpty;
      if (vacia != _descripcionVacia) {
        setState(() => _descripcionVacia = vacia);
      }
    });
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await _service.crear(
        tipo: _tipo,
        area: _area,
        descripcion: _descripcionController.text.trim(),
      );
      if (!mounted) return;
      _descripcionController.clear();
      setState(() {
        _tipo = TipoReporte.queja;
        _area = null;
      });
      CustomDialog.show(
        context,
        title: '¡Gracias!',
        content: const Text('Tu reporte fue enviado.'),
        autoDismiss: true,
        dismissDuration: const Duration(seconds: 2),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = ErrorHandler.friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final puedeEnviar = !_descripcionVacia && _area != null && !_enviando;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tipo',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                  ),
                  const SizedBox(height: 8),
                  _PillDropdown<TipoReporte>(
                    value: _tipo,
                    items: TipoReporte.values,
                    itemLabel: (t) => t.etiqueta,
                    onChanged: _enviando ? null : (t) => setState(() => _tipo = t!),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Área',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                  ),
                  const SizedBox(height: 8),
                  _PillDropdown<AreaReporte>(
                    value: _area,
                    items: AreaReporte.values,
                    itemLabel: (a) => a.etiqueta,
                    hint: 'Selecciona un área',
                    onChanged: _enviando ? null : (a) => setState(() => _area = a),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Descripción',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descripcionController,
                    maxLines: 6,
                    enabled: !_enviando,
                    decoration: InputDecoration(
                      hintText: 'Describa el problema',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.reservePrimary900),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.reservePrimary900),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.reservePrimary900, width: 1.5),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: AppColors.red, fontSize: 13)),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.reservePrimary900,
                        disabledBackgroundColor: AppColors.lightGray,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: puedeEnviar ? _enviar : null,
                      child: _enviando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                            )
                          : const Text(
                              'Enviar reporte',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header plano de esta pantalla — mismo tono (`reservePrimary900`) y
/// mismos íconos/TODO que el header de Home, sin degradado ni avatar
/// (esta pantalla no tiene identidad del socio que mostrar).
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 56, 16, 24),
      color: AppColors.reservePrimary900,
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Reportes',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.white),
            ),
          ),
          IconButton(
            // TODO(backend): destino del carrito (¿Proshop?) sin confirmar
            // — mismo TODO que en el header de Home.
            onPressed: () {},
            icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.white),
          ),
          IconButton(
            // TODO(backend): destino de la campana (¿notificaciones?) sin
            // confirmar — mismo TODO que en el header de Home.
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: AppColors.white),
          ),
        ],
      ),
    );
  }
}

/// Dropdown estilo pill (verde oscuro, texto blanco, flecha en círculo) —
/// mismo componente para Tipo y Area, ninguno inventa su propio estilo.
class _PillDropdown<T> extends StatelessWidget {
  const _PillDropdown({
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.hint,
  });

  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?>? onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.reservePrimary900,
        borderRadius: BorderRadius.circular(24),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: hint != null
              ? Text(hint!, style: const TextStyle(color: AppColors.white, fontSize: 15))
              : null,
          icon: Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
            child: const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.reservePrimary900),
          ),
          dropdownColor: AppColors.reservePrimary900,
          borderRadius: BorderRadius.circular(24),
          style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w600),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(itemLabel(item), style: const TextStyle(color: AppColors.white)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
