import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/water_entry.dart';
import 'package:intl/intl.dart';

class StatisticsScreen extends StatefulWidget {
  final List<WaterEntry> history;

  const StatisticsScreen({Key? key, required this.history}) : super(key: key);

  @override
  _StatisticsScreenState createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with TickerProviderStateMixin {
  String _selectedPeriod = 'Week';

  @override
  Widget build(BuildContext context) {
    // Calculate some basic stats
    double totalWater = widget.history
        .where((entry) => !entry.isReset)
        .fold(0.0, (sum, entry) => sum + entry.amount);
    int daysTracked = widget.history.where((entry) => entry.isReset).length;
    double averageDaily = daysTracked > 0 ? totalWater / daysTracked : 0.0;

    // Prepare chart data
    List<FlSpot> chartData = _getChartData();

    return Scaffold(
      appBar: AppBar(
        title: Text('Statistics'),
        backgroundColor: Colors.blue[700],
      ),
      body: SingleChildScrollView(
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
            SizedBox(height: 30),
            Text(
              'Water Intake Chart',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildPeriodButton('Week'),
                SizedBox(width: 10),
                _buildPeriodButton('Month'),
              ],
            ),
            SizedBox(height: 20),
            Card(
              elevation: 5,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  height: 300,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(show: true),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                _getBottomTitle(value.toInt()),
                                style: TextStyle(fontSize: 12),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return Text('${value.toInt()}ml');
                            },
                            reservedSize: 40,
                          ),
                        ),
                        topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: true),
                      lineBarsData: [
                        LineChartBarData(
                          spots: chartData,
                          isCurved: false,
                          color: Colors.blue,
                          barWidth: 3,
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.blue.withOpacity(0.1),
                          ),
                          dotData: FlDotData(show: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodButton(String period) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor:
            _selectedPeriod == period ? Colors.blue : Colors.grey[300],
        foregroundColor:
            _selectedPeriod == period ? Colors.white : Colors.black,
      ),
      child: Text(period),
    );
  }

  List<FlSpot> _getChartData() {
    List<FlSpot> spots = [];
    DateTime now = DateTime.now();
    int days = _selectedPeriod == 'Week' ? 7 : 30;

    for (int i = days - 1; i >= 0; i--) {
      DateTime date = now.subtract(Duration(days: i));
      double dailyTotal = _getDailyTotal(date);
      spots.add(FlSpot((days - 1 - i).toDouble(), dailyTotal));
    }

    return spots;
  }

  double _getDailyTotal(DateTime date) {
    DateTime startOfDay = DateTime(date.year, date.month, date.day);
    DateTime endOfDay = startOfDay.add(Duration(days: 1));

    return widget.history
        .where((entry) =>
            !entry.isReset &&
            entry.dateTime.isAfter(startOfDay) &&
            entry.dateTime.isBefore(endOfDay))
        .fold(0.0, (sum, entry) => sum + entry.amount);
  }

  String _getBottomTitle(int index) {
    DateTime now = DateTime.now();
    int days = _selectedPeriod == 'Week' ? 7 : 30;
    DateTime date = now.subtract(Duration(days: days - 1 - index));

    if (_selectedPeriod == 'Week') {
      return DateFormat('E').format(date); // Mon, Tue, etc.
    } else {
      return DateFormat('d').format(date); // 1, 2, 3, etc.
    }
  }
}
