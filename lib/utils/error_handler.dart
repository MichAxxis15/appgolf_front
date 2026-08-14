import 'package:flutter/foundation.dart';

import 'app_exception.dart';

/// Traduce cualquier excepción a un mensaje genérico y seguro para el
/// usuario. El detalle técnico (tipo, status code, mensaje crudo) solo va
/// al log de desarrollo, nunca se renderiza en la UI.
class ErrorHandler {
  const ErrorHandler._();

  static String friendlyMessage(Object error) {
    _log(error);

    if (error is AppException) {
      final codigo = error.statusCode;
      if (codigo == null) {
        return 'No se pudo conectar. Revisa tu conexión e inténtalo de nuevo.';
      }
      if (codigo == 400) return 'No se pudo completar la solicitud. Verifica los datos e inténtalo de nuevo.';
      if (codigo == 401) return 'Tu sesión expiró. Inicia sesión de nuevo.';
      if (codigo == 403) return 'No tienes permiso para realizar esta acción.';
      if (codigo == 404) return 'No se encontró la información solicitada.';
      if (codigo == 409) return 'La reserva ya no se puede cancelar en su estado actual.';
      return 'Ocurrió un problema. Inténtalo más tarde.';
    }

    final tipo = error.runtimeType.toString().toLowerCase();
    if (tipo.contains('socketexception') ||
        tipo.contains('clientexception') ||
        tipo.contains('httpexception')) {
      return 'No se pudo conectar. Revisa tu conexión e inténtalo de nuevo.';
    }
    if (tipo.contains('timeoutexception')) {
      return 'La solicitud tardó demasiado. Inténtalo de nuevo.';
    }

    return 'Ocurrió un problema inesperado. Inténtalo de nuevo.';
  }

  static void _log(Object error) {
    if (kDebugMode) {
      debugPrint('[ErrorHandler] ${error.runtimeType}: $error');
    }
  }
}
