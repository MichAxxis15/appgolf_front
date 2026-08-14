import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/producto.dart';
import '../utils/app_exception.dart';

/// Error al consultar productos: falla de red o respuesta no-200.
class ProductoException implements AppException {
  const ProductoException(this.message, {this.statusCode});

  @override
  final String message;
  @override
  final int? statusCode;

  @override
  String toString() => message;
}

class ProductoService {
  Future<List<Producto>> obtenerProductos(String tipo) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/productos').replace(
      queryParameters: {'tipo': tipo},
    );

    late final http.Response response;
    try {
      response = await http.get(uri);
    } catch (e) {
      throw ProductoException('No se pudo conectar con el servidor: $e');
    }

    if (response.statusCode != 200) {
      throw ProductoException(
        'Error del servidor (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((json) => Producto.fromJson(json as Map<String, dynamic>)).toList();
  }
}
