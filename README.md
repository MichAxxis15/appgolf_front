# Paraíso Country Club — App de socios

App móvil (Flutter) para socios del club: reservaciones de actividades, servicios, reportes/sugerencias, mapa del club y perfil de usuario.

## Stack

- Flutter SDK `^3.8.1` (Dart)
- Paquetes principales (`pubspec.yaml`): `provider ^6.1.2`, `http ^1.2.0`, `socket_io_client ^3.1.2`, `google_maps_flutter ^2.5.0`, `geolocator ^14.0.2`, `shared_preferences ^2.2.2`, `google_fonts ^6.3.0`, `table_calendar ^3.1.2`, `qr_flutter ^4.1.0`, `cached_network_image ^3.4.1`

## Requisitos

- Flutter SDK compatible con Dart `^3.8.1`
- Un emulador/dispositivo (Android, iOS, o Chrome para Flutter web)
- El backend (`paraiso-backend`) corriendo si se quiere probar contra datos reales (ver más abajo)

## Cómo correr

```bash
flutter pub get
flutter run
```

Selecciona el dispositivo/emulador cuando Flutter lo pida (o usa `-d chrome`, `-d <device-id>`).

### Conectar con el backend

La URL base del backend se configura en un único lugar: `lib/config/api_config.dart`.

```dart
class ApiConfig {
  static const String baseUrl = 'http://localhost:3000';
}
```

Ajusta el valor según el entorno:

| Entorno | `baseUrl` |
|---|---|
| Chrome / Flutter web (localhost) | `http://localhost:3000` |
| Emulador Android | `http://10.0.2.2:3000` |
| Teléfono físico en la misma red | `http://IP-LAN-de-tu-PC:3000` |

No hay variables de entorno (`.env`) en el front — todo el config de conexión vive en ese archivo.

## Estructura del proyecto

```
lib/
├── config/       # ApiConfig (URL base del backend)
├── constants/    # Colores, íconos, textos estáticos (ej. términos y condiciones)
├── models/       # Modelos de datos (Reservación, Producto, Slot, UserSession, etc.)
├── screens/      # Pantallas, agrupadas por dominio (auth/, reserve/, etc.)
├── services/     # Clientes HTTP/lógica de negocio hacia el backend
├── utils/        # Manejo de errores, excepciones, utilidades
├── widgets/      # Componentes reutilizables (bottom nav, diálogos, cards)
├── routes.dart   # Mapa de rutas nombradas de la app
└── main.dart     # Entry point
```

## Notas

- `AuthService` (`lib/services/auth_service.dart`) es actualmente un **placeholder**: no valida credenciales contra el backend, siempre "autentica" con éxito. Pendiente de conectar con el módulo real de auth.
- Varias secciones de `HomeContentScreen` muestran datos dummy/hardcodeados hasta que existan los endpoints correspondientes — están marcadas en el código con `// TODO(backend)`.
