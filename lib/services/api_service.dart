import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/aqi_model.dart';
import '../utils/constants.dart';

class ApiService {
  final http.Client client;

  ApiService({http.Client? client}) : client = client ?? http.Client();

  int _mapEuropeanAqiTo1To5(double euAqi) {
    if (euAqi <= 20) return 1;
    if (euAqi <= 40) return 2;
    if (euAqi <= 60) return 3;
    if (euAqi <= 80) return 4;
    return 5;
  }

  Future<AqiModel> fetchAqiData(double lat, double lon, String cityName) async {
    // We are using Open-Meteo which is 100% FREE and requires NO API KEY!
    final url = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality?latitude=$lat&longitude=$lon&current=european_aqi,pm10,pm2_5,carbon_monoxide,nitrogen_dioxide,sulphur_dioxide,ozone');
    
    try {
      final response = await client.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final current = data['current'];

        return AqiModel(
          aqi: _mapEuropeanAqiTo1To5((current['european_aqi'] ?? 0).toDouble()),
          co: (current['carbon_monoxide'] ?? 0).toDouble(),
          no: 0.0, // Open-meteo doesn't provide isolated NO, defaults to 0
          no2: (current['nitrogen_dioxide'] ?? 0).toDouble(),
          o3: (current['ozone'] ?? 0).toDouble(),
          so2: (current['sulphur_dioxide'] ?? 0).toDouble(),
          pm25: (current['pm2_5'] ?? 0).toDouble(),
          pm10: (current['pm10'] ?? 0).toDouble(),
          nh3: 0.0,
          cityName: cityName,
        );
      } else {
        throw Exception('Failed to load AQI data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, double>> getCoordinatesFromCity(String query) async {
    // 100% Free Nominatim Geocoding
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
          return {
            'lat': double.parse(first['lat']),
            'lon': double.parse(first['lon'])
          };
        } else {
          throw Exception('City not found');
        }
      } else {
        throw Exception('Failed to search city.');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
