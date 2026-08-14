/// Tipo de reporte que el socio envía en el formulario de Reportes (RF 2.1).
enum TipoReporte {
  queja,
  sugerencia;

  /// Debe coincidir exactamente con lo que espera el backend.
  String get valorBackend {
    switch (this) {
      case TipoReporte.queja:
        return 'QUEJA';
      case TipoReporte.sugerencia:
        return 'SUGERENCIA';
    }
  }

  String get etiqueta {
    switch (this) {
      case TipoReporte.queja:
        return 'Queja';
      case TipoReporte.sugerencia:
        return 'Sugerencia';
    }
  }
}
