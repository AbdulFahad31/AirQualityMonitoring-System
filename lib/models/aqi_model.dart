class AqiModel {
  final int aqi;
  final double co;
  final double no;
  final double no2;
  final double o3;
  final double so2;
  final double pm25;
  final double pm10;
  final double nh3;
  final String cityName;

  AqiModel({
    required this.aqi,
    required this.co,
    required this.no,
    required this.no2,
    required this.o3,
    required this.so2,
    required this.pm25,
    required this.pm10,
    required this.nh3,
    required this.cityName,
  });

  factory AqiModel.fromJson(Map<String, dynamic> json, String city) {
    final list = json['list'][0];
    final components = list['components'];
    final main = list['main'];

    return AqiModel(
      aqi: main['aqi'],
      co: (components['co'] ?? 0).toDouble(),
      no: (components['no'] ?? 0).toDouble(),
      no2: (components['no2'] ?? 0).toDouble(),
      o3: (components['o3'] ?? 0).toDouble(),
      so2: (components['so2'] ?? 0).toDouble(),
      pm25: (components['pm2_5'] ?? 0).toDouble(),
      pm10: (components['pm10'] ?? 0).toDouble(),
      nh3: (components['nh3'] ?? 0).toDouble(),
      cityName: city,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'aqi': aqi,
      'co': co,
      'no': no,
      'no2': no2,
      'o3': o3,
      'so2': so2,
      'pm2_5': pm25,
      'pm10': pm10,
      'nh3': nh3,
      'cityName': cityName,
    };
  }

  factory AqiModel.fromLocalJson(Map<String, dynamic> json) {
    return AqiModel(
      aqi: json['aqi'],
      co: json['co'],
      no: json['no'],
      no2: json['no2'],
      o3: json['o3'],
      so2: json['so2'],
      pm25: json['pm2_5'],
      pm10: json['pm10'],
      nh3: json['nh3'],
      cityName: json['cityName'],
    );
  }
}
