import 'package:flutter/material.dart';

class AqiHelper {
  // OpenWeather AQI is mapped 1: Good, 2: Fair, 3: Moderate, 4: Poor, 5: Very Poor
  static String getAqiCategory(int aqi) {
    switch (aqi) {
      case 1:
        return 'Good';
      case 2:
        return 'Fair';
      case 3:
        return 'Moderate';
      case 4:
        return 'Poor';
      case 5:
        return 'Hazardous';
      default:
        return 'Unknown';
    }
  }

  static Color getAqiColor(int aqi) {
    switch (aqi) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lightGreen;
      case 3:
        return Colors.yellow.shade700;
      case 4:
        return Colors.orange;
      case 5:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static String getHealthMessage(int aqi) {
    switch (aqi) {
      case 1:
        return 'Air quality is considered satisfactory, and air pollution poses little or no risk. Safe for outdoor activities.';
      case 2:
        return 'Air quality is acceptable; however, there may be a moderate health concern for a very small number of individuals.';
      case 3:
        return 'Members of sensitive groups may experience health effects. The general public is not likely to be affected.';
      case 4:
        return 'Everyone may begin to experience health effects; members of sensitive groups may experience more serious health effects. Avoid outdoor exposure.';
      case 5:
        return 'Health alert: everyone may experience more serious health effects. Stay indoors.';
      default:
        return 'No health data available.';
    }
  }

  static List<Color> getGradient(int aqi) {
    final color = getAqiColor(aqi);
    return [
      color.withOpacity(0.8),
      color.withOpacity(1.0),
    ];
  }
}
