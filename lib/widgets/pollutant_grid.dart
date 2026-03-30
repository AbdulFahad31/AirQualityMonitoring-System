import 'package:flutter/material.dart';
import '../models/aqi_model.dart';

class PollutantGrid extends StatelessWidget {
  final AqiModel aqiData;

  const PollutantGrid({Key? key, required this.aqiData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildPollutantCard(context, 'PM2.5', aqiData.pm25),
        _buildPollutantCard(context, 'PM10', aqiData.pm10),
        _buildPollutantCard(context, 'CO', aqiData.co),
        _buildPollutantCard(context, 'NO2', aqiData.no2),
        _buildPollutantCard(context, 'O3', aqiData.o3),
        _buildPollutantCard(context, 'SO2', aqiData.so2),
      ],
    );
  }

  Widget _buildPollutantCard(BuildContext context, String name, double val) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            Text(
              val.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
