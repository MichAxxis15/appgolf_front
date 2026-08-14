import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/area_reporte.dart';
import '../models/tipo_reporte.dart';
import '../utils/app_exception.dart';

/// Error al enviar un reporte: falla de red o respuesta no-200/201.
class ReporteException implements AppException {
  const ReporteException(this.message, {this.statusCode});

  @override
  final String message;
  @override
  final int? statusCode;

  @override
  String toString() => message;
}

/// Envía quejas/sugerencias del socio al backend propio.
///
/// El socioId lo resuelve el backend server-side — el front nunca lo manda
/// (mismo criterio que `ReservacionService.crear()`). `area` es opcional a
/// nivel de servicio (fiel al contrato del backend); que sea obligatorio
/// en la UI es una regla de la pantalla, no de este servicio.
class ReporteService {
  Future<void> crear({
    required TipoReporte tipo,
    required String descripcion,
    AreaReporte? area,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reportes');
    final body = jsonEncode({
      'tipo': tipo.valorBackend,
      'descripcion': descripcion,
      if (area != null) 'area': area.valorBackend,
    });

    late final http.Response response;
    try {
      response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
    } catch (e) {
      throw ReporteException('No se pudo conectar con el servidor: $e');
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw ReporteException(
        'Error del servidor (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }
  }
}
