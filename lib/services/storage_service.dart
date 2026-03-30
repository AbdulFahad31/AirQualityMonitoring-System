import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/aqi_model.dart';
import '../utils/constants.dart';

class StorageService {
  Future<void> saveLastAqiData(AqiModel aqiData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.lastAqiKey, json.encode(aqiData.toJson()));
  }

  Future<AqiModel?> getLastAqiData() async {
    final prefs = await SharedPreferences.getInstance();
    final dataString = prefs.getString(AppConstants.lastAqiKey);
    if (dataString != null) {
      final Map<String, dynamic> data = json.decode(dataString);
      return AqiModel.fromLocalJson(data);
    }
    return null;
  }

  Future<void> saveRecentSearch(String city) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> searches = prefs.getStringList(AppConstants.recentSearchesKey) ?? [];
    if (!searches.contains(city)) {
      searches.insert(0, city);
      if (searches.length > 5) {
        searches = searches.sublist(0, 5);
      }
      await prefs.setStringList(AppConstants.recentSearchesKey, searches);
    }
  }

  Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(AppConstants.recentSearchesKey) ?? [];
  }
}
