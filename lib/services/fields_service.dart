import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class FieldService {
  static const String baseUrl = 'http://localhost:3000/api/fields';

  static Future<List<LatLng>> getFieldBoundary() async {
    final res = await http.get(Uri.parse(baseUrl));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);

      final field = data['data'][0];
      final coords = field['boundary']['coordinates'][0];

      return coords.map<LatLng>((c) => LatLng(c[1], c[0])).toList();
    } else {
      throw Exception('Error al obtener fields');
    }
  }
}
