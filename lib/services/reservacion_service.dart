import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/reservacion.dart';
import '../models/reservacion_detalle.dart';
import '../utils/app_exception.dart';

/// Error al consultar reservaciones: falla de red o respuesta no-200.
class ReservacionException implements AppException {
  const ReservacionException(this.message, {this.statusCode});

  @override
  final String message;
  @override
  final int? statusCode;

  @override
  String toString() => message;
}

/// Punto único del que la UI obtiene las reservas del socio.
///
/// Hoy solo lee del backend propio. La pantalla depende de este servicio,
/// no de la fuente concreta: cuando DATUM aporte reservas propias, se
/// combinan/alternan aquí dentro sin que la UI cambie.
class ReservacionService {
  Future<List<Reservacion>> obtenerReservas(String socioId) async {
    final reservasPropias = await _obtenerDeBackendPropio(socioId);

    // TODO: fuente DATUM se agregará aquí — traer las reservas que vivan
    // en DATUM y fusionarlas (o alternar la fuente) con `reservasPropias`
    // antes de devolver la lista final a la pantalla.

    return reservasPropias;
  }

  Future<List<Reservacion>> _obtenerDeBackendPropio(String socioId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reservaciones').replace(
      queryParameters: {'socioId': socioId},
    );

    late final http.Response response;
    try {
      response = await http.get(uri);
    } catch (e) {
      throw ReservacionException('No se pudo conectar con el servidor: $e');
    }

    if (response.statusCode != 200) {
      throw ReservacionException(
        'Error del servidor (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((json) => Reservacion.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Detalle completo de una reserva (slot, invitados, productos) para la
  /// pantalla de solo lectura. No toca DATUM.
  Future<ReservacionDetalle> obtenerDetalle(String id) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reservaciones/$id');

    late final http.Response response;
    try {
      response = await http.get(uri);
    } catch (e) {
      throw ReservacionException('No se pudo conectar con el servidor: $e');
    }

    if (response.statusCode != 200) {
      throw ReservacionException(
        'Error del servidor (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }

    return ReservacionDetalle.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// Cancelación local de una reserva (no toca DATUM). El backend puede
  /// dejarla en CANCELACION_PENDIENTE en vez de CANCELADA de inmediato;
  /// se devuelve la reserva tal como la reporta el backend, no un estado
  /// inventado en el cliente.
  Future<Reservacion> cancelarReserva(String id) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reservaciones/$id');

    late final http.Response response;
    try {
      response = await http.delete(uri);
    } catch (e) {
      throw ReservacionException('No se pudo conectar con el servidor: $e');
    }

    if (response.statusCode != 200 && response.statusCode != 202) {
      throw ReservacionException(
        'Error del servidor (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }

    return Reservacion.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// Crea una reserva en el backend propio (no toca DATUM). El front solo
  /// manda intención — actividad/horario/invitados/productos — nunca
  /// precios ni identidad (socio/dependiente): eso lo resuelve el backend.
  /// `idempotencyKey` debe ser estable entre reintentos del mismo intento
  /// de reserva para que el backend deduplique en vez de crear duplicados.
  /// La respuesta trae el mismo shape que `GET /reservaciones/:id` (slot +
  /// invitados + productos).
  Future<ReservacionDetalle> crear({
    required String datumHoraId,
    required DateTime fecha,
    required String hora,
    required String actividad,
    required String actividadId,
    required String idempotencyKey,
    required String metodoPago,
    List<Map<String, String>> invitados = const [],
    List<Map<String, Object>> productos = const [],
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reservaciones');
    // El backend espera "YYYY-MM-DD" y hace `fecha.split('-').map(Number)`
    // — un ISO 8601 completo (con hora/zona) corrompería ese parseo.
    final fechaIso =
        '${fecha.year.toString().padLeft(4, '0')}-'
        '${fecha.month.toString().padLeft(2, '0')}-'
        '${fecha.day.toString().padLeft(2, '0')}';
    final body = jsonEncode({
      'datumHoraId': datumHoraId,
      'fecha': fechaIso,
      'hora': hora,
      'actividad': actividad,
      'actividadId': actividadId,
      'idempotencyKey': idempotencyKey,
      'metodoPago': metodoPago,
      if (invitados.isNotEmpty) 'invitados': invitados,
      if (productos.isNotEmpty) 'productos': productos,
    });

    late final http.Response response;
    try {
      response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
    } catch (e) {
      throw ReservacionException('No se pudo conectar con el servidor: $e');
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw ReservacionException(
        'Error del servidor (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }

    return ReservacionDetalle.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// Reemplaza la lista completa de invitados de una reserva (RF Modificar).
  /// El backend valida estado, anti-IDOR, solo-proshop, cutoff 1h,
  /// actividad y maxInvitados, y recalcula el total server-side — el front
  /// no manda precios. Mismo shape de invitado que `crear()`.
  Future<ReservacionDetalle> modificarInvitados({
    required String id,
    required List<Map<String, String>> invitados,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reservaciones/$id/invitados');
    final body = jsonEncode({'invitados': invitados});

    late final http.Response response;
    try {
      response = await http.patch(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
    } catch (e) {
      throw ReservacionException('No se pudo conectar con el servidor: $e');
    }

    if (response.statusCode != 200) {
      throw ReservacionException(
        'Error del servidor (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }

    return ReservacionDetalle.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
