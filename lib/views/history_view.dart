import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/aqi_viewmodel.dart';
import '../widgets/history_chart.dart';
import '../utils/aqi_helper.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AQI History Trend'),
      ),
      body: Consumer<AqiViewModel>(
        builder: (context, viewModel, child) {
          final history = viewModel.history;
          
          if (history.isEmpty) {
            return const Center(child: Text('No historical data available.'));
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent AQI Trend',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                HistoryChart(history: history),
                const SizedBox(height: 32),
                const Text(
                  'History Records',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      // Show latest on top
                      final record = history[history.length - 1 - index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AqiHelper.getAqiColor(record.aqi),
                            child: Text(
                              record.aqi.toString(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(record.cityName),
                          subtitle: Text('Category: ${AqiHelper.getAqiCategory(record.aqi)}'),
                          trailing: Text(
                            'PM2.5: ${record.pm25.toStringAsFixed(1)}',
                            style: TextStyle(color: Theme.of(context).colorScheme.primary),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
