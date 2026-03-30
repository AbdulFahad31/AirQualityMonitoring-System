import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../models/aqi_model.dart';
import '../services/mapbox_service.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';

class RouteAqiPoint {
  final LatLng position;
  final AqiModel aqi;

  RouteAqiPoint({required this.position, required this.aqi});
}

class RouteViewModel with ChangeNotifier {
  final RouteService _routeService = RouteService();
  final ApiService _apiService = ApiService();
  final LocationService _locationService = LocationService();

  bool _isLoading = false;
  String? _error;
  List<LatLng> _routeCoordinates = [];
  List<RouteAqiPoint> _aqiPoints = [];
  
  LatLng? _origin;
  LatLng? _destination;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<LatLng> get routeCoordinates => _routeCoordinates;
  List<RouteAqiPoint> get aqiPoints => _aqiPoints;
  LatLng? get origin => _origin;
  LatLng? get destination => _destination;

  RouteViewModel() {
    _initCurrentLocation();
  }

  Future<void> _initCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentPosition();
      _origin = LatLng(position.latitude, position.longitude);
      notifyListeners();
    } catch (e) {
      debugPrint("Could not get current location: $e");
    }
  }

  Future<void> planRoute(String destinationQuery) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_origin == null) {
        await _initCurrentLocation();
        if (_origin == null) {
            throw Exception("Could not determine your current location. Please check location permissions.");
        }
      }

      // 1. Geocode destination
      _destination = await _routeService.getCoordinatesFromQuery(destinationQuery);

      // 2. Fetch driving route
      _routeCoordinates = await _routeService.getRoute(_origin!, _destination!);

      if (_routeCoordinates.isEmpty) {
        throw Exception("Could not map a route.");
      }

      // 3. Sample points along the route to query AQI
      int sampleCount = 5; // e.g. start, mid-points, end
      List<LatLng> sampledPositions = [];
      if (_routeCoordinates.length <= sampleCount) {
        sampledPositions = List.from(_routeCoordinates);
      } else {
        double step = _routeCoordinates.length / (sampleCount - 1);
        for (int i = 0; i < sampleCount - 1; i++) {
          sampledPositions.add(_routeCoordinates[(i * step).floor()]);
        }
        sampledPositions.add(_routeCoordinates.last);
      }

      // 4. Fetch AQI for each point
      _aqiPoints = [];
      for (int i = 0; i < sampledPositions.length; i++) {
        final pos = sampledPositions[i];
        try {
          // Add small delay to not hit rate limits on free tier
          if (i > 0) await Future.delayed(const Duration(milliseconds: 500));
          
          final aqiModel = await _apiService.fetchAqiData(
              pos.latitude, pos.longitude, 'Waypoint ${i + 1}');
          _aqiPoints.add(RouteAqiPoint(position: pos, aqi: aqiModel));
        } catch (e) {
          debugPrint("Failed AQI: $e");
        }
      }

    } catch (e) {
      _error = e.toString().replaceAll("Exception: ", "");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearRoute() {
    _routeCoordinates = [];
    _aqiPoints = [];
    _origin = null;
    _destination = null;
    notifyListeners();
  }
}
