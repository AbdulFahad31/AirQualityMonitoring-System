import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../utils/constants.dart';

class RouteService {
  final http.Client client;

  RouteService({http.Client? client}) : client = client ?? http.Client();

  Future<List<LatLng>> getRoute(LatLng origin, LatLng destination) async {
    // Open Source Routing Machine (OSRM) - FREE
    final url = Uri.parse(
        '${AppConstants.osrmDirectionsBaseUrl}/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}?geometries=geojson');

    try {
      final response = await client.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'] as List;
        if (routes.isNotEmpty) {
          final geometry = routes[0]['geometry'];
          final coordinates = geometry['coordinates'] as List;
          
          return coordinates.map((coord) {
            return LatLng(coord[1] as double, coord[0] as double);
          }).toList();
        } else {
          throw Exception('No route found on map');
        }
      } else {
        throw Exception('Failed to load route: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error while routing: $e');
    }
  }

  Future<LatLng> getCoordinatesFromQuery(String query) async {
    // Using Nominatim (OpenStreetMap) Geocoding - 100% FREE without any API Key!
    final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=1');

    try {
      final response = await client.get(url, headers: {
        'User-Agent': 'FlutterApp/1.0 (AirQualityMonitoring)'
      });
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          final first = data[0];
          return LatLng(double.parse(first['lat']), double.parse(first['lon']));
        } else {
          throw Exception('Location not found');
        }
      } else {
        throw Exception('Failed to search location.');
      }
    } catch (e) {
      throw Exception('Network error while geocoding: $e');
    }
  }
}
