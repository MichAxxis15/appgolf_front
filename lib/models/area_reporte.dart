/// Área del club a la que refiere un reporte (RF 2.1). Debe coincidir
/// exactamente con el enum `Area` del backend (paraiso-backend) — mismo
/// patrón label/valorBackend que [TipoReporte].
enum AreaReporte {
  campoDeGolf,
  tenis,
  padel,
  estetica,
  yoga,
  restaurante,
  vistaAlLago,
  proshop,
  recepcionServicioAlSocio,
  otro;

  /// Debe coincidir exactamente con lo que espera el backend.
  String get valorBackend {
    switch (this) {
      case AreaReporte.campoDeGolf:
        return 'CAMPO_DE_GOLF';
      case AreaReporte.tenis:
        return 'TENIS';
      case AreaReporte.padel:
        return 'PADEL';
      case AreaReporte.estetica:
        return 'ESTETICA';
      case AreaReporte.yoga:
        return 'YOGA';
      case AreaReporte.restaurante:
        return 'RESTAURANTE';
      case AreaReporte.vistaAlLago:
        return 'VISTA_AL_LAGO';
      case AreaReporte.proshop:
        return 'PROSHOP';
      case AreaReporte.recepcionServicioAlSocio:
        return 'RECEPCION_SERVICIO_AL_SOCIO';
      case AreaReporte.otro:
        return 'OTRO';
    }
  }

  String get etiqueta {
    switch (this) {
      case AreaReporte.campoDeGolf:
        return 'Campo de golf';
      case AreaReporte.tenis:
        return 'Tenis';
      case AreaReporte.padel:
        return 'Padel';
      case AreaReporte.estetica:
        return 'Estética';
      case AreaReporte.yoga:
        return 'Yoga';
      case AreaReporte.restaurante:
        return 'Restaurante';
      case AreaReporte.vistaAlLago:
        return 'Vista al Lago';
      case AreaReporte.proshop:
        return 'Proshop';
      case AreaReporte.recepcionServicioAlSocio:
        return 'Recepción / Servicio al socio';
      case AreaReporte.otro:
        return 'Otro';
    }
  }
}
