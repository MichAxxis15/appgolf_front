import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/fields_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;

  final LatLng _center = LatLng(18.8275883911114, -99.20399201323852);
  final LatLngBounds _bounds = LatLngBounds(
    southwest: LatLng(18.825, -99.207),
    northeast: LatLng(18.830, -99.200),
  );

  /// Polígonos que vendrán desde la API
  Set<Polygon> _polygons = {};

  /// Mock de usuarios (tú luego los vas a reemplazar por datos reales)
  final List<Map<String, dynamic>> users = [
    {'name': 'Socio 1', 'position': LatLng(18.828, -99.204), 'type': 'Socio'},
    {'name': 'Miembro 1', 'position': LatLng(18.826, -99.202), 'type': 'Miembro'},
    {'name': 'Caddie 1', 'position': LatLng(18.8275, -99.205), 'type': 'Caddie'},
    {'name': 'Marshall', 'position': LatLng(18.829, -99.203), 'type': 'Marshall'},
  ];

  final Map<String, IconData> iconMapping = {
    'Socio': Icons.circle,
    'Miembro': Icons.circle,
    'Caddie': Icons.circle,
    'Marshall': Icons.person,
  };

  final Map<String, Color> colorMapping = {
    'Socio': Colors.red,
    'Miembro': Colors.blue,
    'Caddie': Colors.brown,
    'Marshall': Colors.pink,
  };

  @override
  void initState() {
    super.initState();
    _loadFieldPolygon(); // Cargar polígonos desde tu API
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FutureBuilder<Set<Marker>>(
            future: _createMarkers(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: CameraPosition(target: _center, zoom: 16),
                minMaxZoomPreference: const MinMaxZoomPreference(15, 19),
                mapType: MapType.normal,
                myLocationEnabled: false,
                zoomControlsEnabled: false,
                cameraTargetBounds: CameraTargetBounds(_bounds),
                markers: snapshot.data!,
                polygons: _polygons, // ← MOSTRAR POLÍGONO DEL API
              );
            },
          ),

          // Clima
          Positioned(
            bottom: 100,
            left: 10,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.wb_sunny, color: Colors.orange),
                  SizedBox(width: 5),
                  Text("22°", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),

          // Leyenda
          Positioned(
            bottom: 20,
            left: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 15,
                runSpacing: 8,
                children: [
                  _legendItem(Icons.circle, Colors.red, 'Socio'),
                  _legendItem(Icons.circle, Colors.blue, 'Miembro'),
                  _legendItem(Icons.circle, Colors.brown, 'Caddie'),
                  _legendItem(Icons.person, Colors.pink, 'Marshall'),
                  _legendItem(Icons.directions_car, Colors.black, 'Carrito Renta'),
                  _legendItem(Icons.local_bar, Colors.orange, 'Carrito Bar'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------------------------------------------------------
  /// Cargar polígonos desde tu API
  /// ---------------------------------------------------------
  Future<void> _loadFieldPolygon() async {
    try {
      final points = await FieldService.getFieldBoundary();

      setState(() {
        _polygons.add(
          Polygon(
            polygonId: const PolygonId("field_boundary"),
            points: points,
            strokeColor: Colors.green,
            strokeWidth: 3,
            fillColor: Colors.green.withOpacity(0.20),
          ),
        );
      });
    } catch (e) {
      debugPrint("Error cargando polígono: $e");
    }
  }

  /// ---------------------------------------------------------
  /// MARKERS
  /// ---------------------------------------------------------
  Future<Set<Marker>> _createMarkers() async {
    Set<Marker> markers = {};

    for (var user in users) {
      final bitmap = await _iconToBitmap(
        iconMapping[user['type']]!,
        colorMapping[user['type']]!,
      );

      markers.add(
        Marker(
          markerId: MarkerId(user['name']),
          position: user['position'],
          infoWindow: InfoWindow(title: user['name']),
          icon: bitmap,
        ),
      );
    }

    return markers;
  }

  Future<BitmapDescriptor> _iconToBitmap(IconData iconData, Color color) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = 100.0;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(iconData.codePoint),
      style: TextStyle(
        fontSize: size,
        fontFamily: iconData.fontFamily,
        color: color,
      ),
    );

    textPainter.layout();
    textPainter.paint(canvas, const Offset(0, 0));

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  Widget _legendItem(IconData iconData, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(iconData, color: color, size: 20.0),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
