import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/water_entry.dart';
import 'package:intl/intl.dart';
import 'dart:collection';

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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Water Intake Stats',
              style: GoogleFonts.poppins(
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
              style: GoogleFonts.poppins(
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
                      minX: 0,
                      maxX: _selectedPeriod == 'Week' ? 6 : 11,
                      gridData: FlGridData(
                        show: true,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey.withOpacity(0.3),
                            strokeWidth: 1,
                          );
                        },
                        getDrawingVerticalLine: (value) {
                          // For week view, only show vertical lines at integer positions (0-6)
                          if (_selectedPeriod == 'Week' && value == value.toDouble()) {
                            return FlLine(
                              color: Colors.grey.withOpacity(0.3),
                              strokeWidth: 1,
                            );
                          }
                          // For month view, use default behavior
                          return FlLine(
                            color: Colors.grey.withOpacity(0.1),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                _getBottomTitle(value.toInt()),
                                style: TextStyle(fontSize: 12),
                              );
                            },
                            // This is the key fix - specify exactly where to put titles for week view
                            interval: _selectedPeriod == 'Week' ? 1 : null,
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
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
            SizedBox(height: 30),
            Text(
              'Drink Types Chart',
              style: GoogleFonts.poppins(
                fontSize: 20,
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
                    SizedBox(
                      height: 300,
                      child: BarChart(
                        BarChartData(
                          gridData: FlGridData(show: true),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  var totals = _getDrinkTypeTotals();
                                  var keys = totals.keys.toList();
                                  if (value.toInt() < keys.length) {
                                    return Text(
                                      keys[value.toInt()],
                                      style: TextStyle(fontSize: 10),
                                    );
                                  }
                                  return Text('');
                                },
                                reservedSize: 40,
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
                          barGroups: _getBarGroups(),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'The most consumed drink was: ${_getMostFrequentDrink()}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue[700],
                      ),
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

    if (_selectedPeriod == 'Week') {
      // Znajdź najbliższy poniedziałek (początek tygodnia)
      DateTime startOfWeek = _getStartOfWeek(now);

      // Generuj dane dla 7 dni od poniedziałku do niedzieli
      for (int i = 0; i < 7; i++) {
        DateTime date = startOfWeek.add(Duration(days: i));
        double dailyTotal = _getDailyTotal(date);
        spots.add(FlSpot(i.toDouble(), dailyTotal));
      }
    } else {
      // Month: current year from January to December
      for (int i = 0; i < 12; i++) {
        DateTime monthStart = DateTime(now.year, i + 1, 1);
        double monthlyTotal = _getMonthlyTotal(monthStart);
        spots.add(FlSpot(i.toDouble(), monthlyTotal));
      }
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

  double _getMonthlyTotal(DateTime monthStart) {
    DateTime startOfMonth = DateTime(monthStart.year, monthStart.month, 1);
    DateTime endOfMonth = DateTime(monthStart.year, monthStart.month + 1, 1);

    return widget.history
        .where((entry) =>
            !entry.isReset &&
            entry.dateTime.isAfter(startOfMonth) &&
            entry.dateTime.isBefore(endOfMonth))
        .fold(0.0, (sum, entry) => sum + entry.amount);
  }

  DateTime _getStartOfWeek(DateTime date) {
    // Oblicz ile dni trzeba cofnąć aby dotrzeć do poniedziałku
    // DateTime.weekday: 1 = Monday, 7 = Sunday
    int daysFromMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day).subtract(Duration(days: daysFromMonday));
  }

  String _getBottomTitle(int index) {
    if (_selectedPeriod == 'Week') {
      DateTime startOfWeek = _getStartOfWeek(DateTime.now());
      DateTime date = startOfWeek.add(Duration(days: index));
      return DateFormat('E').format(date); // Mon, Tue, etc.
    } else {
      // Month: show month names from Jan to Dec
      DateTime monthDate = DateTime(DateTime.now().year, index + 1, 1);
      return DateFormat('MMM').format(monthDate); // Jan, Feb, etc.
    }
  }

  Map<String, double> _getDrinkTypeTotals() {
    Map<String, double> totals = {};
    DateTime now = DateTime.now();
    int days = _selectedPeriod == 'Week' ? 7 : 30;
    DateTime startDate = now.subtract(Duration(days: days - 1));

    for (var entry in widget.history) {
      if (!entry.isReset && entry.dateTime.isAfter(startDate)) {
        totals[entry.drinkType] = (totals[entry.drinkType] ?? 0) + entry.amount;
      }
    }

    return totals;
  }

  String _getMostFrequentDrink() {
    var totals = _getDrinkTypeTotals();
    if (totals.isEmpty) return 'None';

    var sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key;
  }

  List<BarChartGroupData> _getBarGroups() {
    var totals = _getDrinkTypeTotals();
    List<BarChartGroupData> groups = [];
    int index = 0;
    totals.forEach((key, value) {
      groups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: value,
              color: _getDrinkColor(key),
              width: 20,
            ),
          ],
        ),
      );
      index++;
    });
    return groups;
  }

  Color _getDrinkColor(String drinkType) {
    switch (drinkType) {
      case 'Water':
        return Colors.blue;
      case 'Coffee':
        return Colors.brown;
      case 'Tea':
        return Colors.orange;
      case 'Soda':
        return Colors.red;
      case 'Juice':
        return Colors.green;
      case 'Milk':
        return Colors.white;
      default:
        return Colors.blue;
    }
  }
}
