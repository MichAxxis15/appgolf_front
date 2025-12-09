import 'package:google_maps_flutter/google_maps_flutter.dart';
class SocketService {
  final List<Map<String, dynamic>> _users = [
    {
      'name': 'Juan',
      'type': 'Socio',
      'position': LatLng(18.8278, -99.2040),
    },
    {
      'name': 'Ana',
      'type': 'Miembro',
      'position': LatLng(18.8285, -99.2035),
    },
    {
      'name': 'Carlos',
      'type': 'Caddie',
      'position': LatLng(18.8265, -99.2025),
    },
  ];

  List<Map<String, dynamic>> get users => _users;
}
