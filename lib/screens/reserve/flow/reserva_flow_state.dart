import 'package:uuid/uuid.dart';

import '../../../models/invitado.dart';
import '../../../models/producto_seleccionado.dart';
import '../../../models/reservacion_detalle.dart';
import '../../../models/slot.dart';
import 'reserva_step.dart';

/// Cantidad fija de espacios para invitados en el paso 3.
const int maxInvitados = 4;

/// Asocia el `tipo` de cada [Producto] con el [ReservaStep] al que
/// pertenece, para poder filtrar `productosSeleccionados` por pasos
/// activos en `productosActivos`.
const Map<String, ReservaStep> _pasoPorTipoProducto = {
  'EQUIPO': ReservaStep.equipo,
  'CADDIE': ReservaStep.caddies,
  'ACCESORIO': ReservaStep.accesorios,
};

/// Estado compartido del flujo de reserva de 8 pasos.
///
/// Se pasa por referencia entre los pasos (lifted state, sin provider) y se
/// va llenando conforme el usuario avanza. Los campos de los pasos 4-6 son
/// placeholders sin tipar todavía: se definen cuando se construya cada paso.
class ReservaFlowState {
  /// Se genera una sola vez, al construir el estado (una vez por wizard —
  /// ver `ReservaFlowScreen`), y nunca cambia. El paso 8 la manda en cada
  /// intento de creación: si el usuario reintenta tras un error de red o
  /// hace doble tap, el backend recibe la MISMA key y deduplica en vez de
  /// crear una reserva por intento.
  final String idempotencyKey = const Uuid().v4();

  // Paso 1 — actividad
  String? actividad;

  // Paso 2 — fecha y horario
  DateTime? fecha;
  Slot? slot;

  // Paso 3 — amigos/invitados. Lista de tamaño fijo (maxInvitados): los
  // invitados van compactados al inicio, null representa un espacio libre.
  List<Invitado?> invitados = List<Invitado?>.filled(maxInvitados, null);

  // Pasos 4-6 — equipo, caddies y accesorios. Una sola lista para los tres
  // tipos: Producto.tipo ya distingue EQUIPO/CADDIE/ACCESORIO, así que el
  // resumen (paso 7) filtra por tipo en vez de mantener listas separadas.
  List<ProductoSeleccionado> productosSeleccionados = [];

  // Resultado de crear() al pagar (modal de pago, disparado desde el
  // paso 7). Null hasta ese momento; el paso 8 lo lee para mostrar la
  // reserva creada. El `codigoQr` dentro de `reservacion` nace en null:
  // la reserva arranca en PENDIENTE_SINCRONIZACION hasta que DATUM lo
  // genere — no es un bug, es el estado esperado recién creada.
  ReservacionDetalle? reservaCreada;

  /// Invitados capturados, pero solo si el paso de invitados está activo
  /// en [activeSteps]. El dato crudo en [invitados] NUNCA se purga al
  /// cambiar de actividad — así no se pierde lo capturado si el usuario
  /// vuelve a una actividad que sí los usa. Este método es el único
  /// punto por el que Resumen y la creación de reserva deben leer
  /// invitados: así nunca se muestran ni se envían invitados "fantasma"
  /// de una actividad que ya no aplica.
  List<Invitado> invitadosActivos(List<ReservaStep> activeSteps) {
    if (!activeSteps.contains(ReservaStep.invitados)) return const [];
    return invitados.whereType<Invitado>().toList();
  }

  /// Igual que [invitadosActivos] pero para productos: filtra por el
  /// paso (equipo/caddies/accesorios) al que pertenece cada producto
  /// según su `tipo`. El dato crudo en [productosSeleccionados] tampoco
  /// se purga al cambiar de actividad.
  List<ProductoSeleccionado> productosActivos(List<ReservaStep> activeSteps) {
    return productosSeleccionados.where((p) {
      final paso = _pasoPorTipoProducto[p.producto.tipo];
      return paso != null && activeSteps.contains(paso);
    }).toList();
  }
}
