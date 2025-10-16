import 'package:flutter/material.dart';
import '../models/water_entry.dart';

class StatisticsScreen extends StatelessWidget {
  final List<WaterEntry> history;

  const StatisticsScreen({Key? key, required this.history}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Calculate some basic stats
    double totalWater = history
        .where((entry) => !entry.isReset)
        .fold(0.0, (sum, entry) => sum + entry.amount);
    int daysTracked = history.where((entry) => entry.isReset).length;
    double averageDaily = daysTracked > 0 ? totalWater / daysTracked : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Statistics'),
        backgroundColor: Colors.blue[700],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Water Intake Stats',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 20),
            Card(
              elevation: 5,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      title: Text('Total Water Consumed'),
                      subtitle: Text('${totalWater.toInt()} ml'),
                      leading: Icon(Icons.local_drink, color: Colors.blue),
                    ),
                    Divider(),
                    ListTile(
                      title: Text('Days Tracked'),
                      subtitle: Text('$daysTracked days'),
                      leading: Icon(Icons.calendar_today, color: Colors.blue),
                    ),
                    Divider(),
                    ListTile(
                      title: Text('Average Daily Intake'),
                      subtitle: Text('${averageDaily.toInt()} ml'),
                      leading: Icon(Icons.bar_chart, color: Colors.blue),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
