import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/slot.dart';
import '../utils/app_exception.dart';

/// Error al consultar disponibilidad: falla de red o respuesta no-200.
class DisponibilidadException implements AppException {
  const DisponibilidadException(this.message, {this.statusCode});

  @override
  final String message;
  @override
  final int? statusCode;

  @override
  String toString() => message;
}

class DisponibilidadService {
  static String _formatearFecha(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '$anio-$mes-$dia';
  }

  Future<List<Slot>> obtenerDisponibilidad(DateTime fecha, String actividad) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/disponibilidad').replace(
      queryParameters: {
        'fecha': _formatearFecha(fecha),
        'actividad': actividad,
      },
    );

    late final http.Response response;
    try {
      response = await http.get(uri);
    } catch (e) {
      throw DisponibilidadException('No se pudo conectar con el servidor: $e');
    }

    if (response.statusCode != 200) {
      throw DisponibilidadException(
        'Error del servidor (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((json) => Slot.fromJson(json as Map<String, dynamic>)).toList();
  }
}
