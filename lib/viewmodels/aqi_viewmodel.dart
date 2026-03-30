import 'package:flutter/material.dart';
import '../models/aqi_model.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

class AqiViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocationService _locationService = LocationService();
  final StorageService _storageService = StorageService();

  AqiModel? _currentAqi;
  AqiModel? get currentAqi => _currentAqi;

  final List<AqiModel> _history = [];
  List<AqiModel> get history => _history;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<String> _recentSearches = [];
  List<String> get recentSearches => _recentSearches;

  Future<void> loadInitialData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // First, try to load cached data for immediate display
      _currentAqi = await _storageService.getLastAqiData();
      _recentSearches = await _storageService.getRecentSearches();
      if (_currentAqi != null) {
        _history.add(_currentAqi!);
        notifyListeners();
      }

      // Then fetch current position
      final position = await _locationService.getCurrentPosition();
      final city = await _locationService.getCityFromCoordinates(position.latitude, position.longitude);
      
      // Fetch fresh data
      await _fetchData(position.latitude, position.longitude, city);
    } catch (e) {
      if (_currentAqi == null) {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchCity(String cityName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final coords = await _apiService.getCoordinatesFromCity(cityName);
      await _fetchData(coords['lat']!, coords['lon']!, cityName);
      await _storageService.saveRecentSearch(cityName);
      _recentSearches = await _storageService.getRecentSearches();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchData(double lat, double lon, String city) async {
    try {
      final aqiData = await _apiService.fetchAqiData(lat, lon, city);
      _currentAqi = aqiData;
      _history.add(aqiData);
      if (_history.length > 10) _history.removeAt(0); // keep last 10
      await _storageService.saveLastAqiData(aqiData);
    } catch (e) {
      rethrow;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
