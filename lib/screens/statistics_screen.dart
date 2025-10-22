import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/water_entry.dart';
import 'package:intl/intl.dart';
import 'dart:collection';

class StatisticsScreen extends StatefulWidget {
  final List<WaterEntry> history;
  final bool isDarkMode;

  const StatisticsScreen({Key? key, required this.history, required this.isDarkMode}) : super(key: key);

  @override
  _StatisticsScreenState createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with TickerProviderStateMixin {
  String _selectedPeriod = 'Week';

  Color _getBackgroundColor() {
    return widget.isDarkMode ? Color(0xFF121212) : Colors.white;
  }

  Color _getCardColor() {
    return widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white;
  }

  Color _getPrimaryColor() {
    return widget.isDarkMode ? Colors.blue[300]! : Colors.blue[900]!;
  }

  Color _getSecondaryColor() {
    return widget.isDarkMode ? Colors.grey[300]! : Colors.blue[800]!;
  }

  Color _getAccentColor() {
    return widget.isDarkMode ? Colors.blue[400]! : Colors.blue[700]!;
  }

  Color _getContainerColor() {
    return widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.blue[50]!;
  }

  Color _getIconBackgroundColor() {
    return widget.isDarkMode ? Colors.blue[800]!.withOpacity(0.3) : Colors.blue[100]!;
  }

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
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App Header
              _buildAppHeader(),
              
              const SizedBox(height: 24),

              // Statistics Cards
              _buildStatisticsCards(totalWater, daysTracked, averageDaily),

              const SizedBox(height: 24),

              // Chart Section
              _buildChartSection(chartData),

              const SizedBox(height: 24),

              // Drink Types Section
              _buildDrinkTypesSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Statistics 📊',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Track your hydration progress',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: _getSecondaryColor(),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: widget.isDarkMode
                  ? LinearGradient(
                      colors: [Colors.blue[800]!, Colors.blue[600]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(
                      colors: [Colors.blue[100]!, Colors.lightBlue[100]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(widget.isDarkMode ? 0.3 : 0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.analytics_outlined,
              color: widget.isDarkMode ? Colors.blue[200] : Colors.blue[700],
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsCards(double totalWater, int daysTracked, double averageDaily) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _getPrimaryColor(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Water',
                '${totalWater.toInt()} ml',
                Icons.local_drink_outlined,
                widget.isDarkMode
                    ? [Colors.blue[600]!, Colors.blue[400]!]
                    : [Colors.blue[500]!, Colors.lightBlue[400]!],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Days Tracked',
                '$daysTracked days',
                Icons.calendar_today_outlined,
                widget.isDarkMode
                    ? [Colors.green[600]!, Colors.green[400]!]
                    : [Colors.green[500]!, Colors.lightGreen[400]!],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildStatCard(
          'Average Daily',
          '${averageDaily.toInt()} ml',
          Icons.timeline_outlined,
          widget.isDarkMode
              ? [Colors.orange[600]!, Colors.orange[400]!]
              : [Colors.orange[500]!, Colors.orange[300]!],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, List<Color> colors) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(widget.isDarkMode ? 0.4 : 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(List<FlSpot> chartData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getContainerColor(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Water Intake',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getCardColor(),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    _buildPeriodChip('Week'),
                    const SizedBox(width: 8),
                    _buildPeriodChip('Month'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: _selectedPeriod == 'Week' ? 6 : 11,
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.blue.withOpacity(widget.isDarkMode ? 0.1 : 0.2),
                      strokeWidth: 1,
                    );
                  },
                  getDrawingVerticalLine: (value) {
                    if (_selectedPeriod == 'Week' && value == value.toDouble()) {
                      return FlLine(
                        color: Colors.blue.withOpacity(widget.isDarkMode ? 0.1 : 0.2),
                        strokeWidth: 1,
                      );
                    }
                    return FlLine(
                      color: Colors.blue.withOpacity(widget.isDarkMode ? 0.05 : 0.1),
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
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _getBottomTitle(value.toInt()),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: _getSecondaryColor(),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                      interval: _selectedPeriod == 'Week' ? 1 : null,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}ml',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: _getSecondaryColor(),
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                      reservedSize: 50,
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.3),
                    width: 1,
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: chartData,
                    isCurved: false,
                    color: widget.isDarkMode ? Colors.blue[300]! : Colors.blue,
                    barWidth: 4,
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: widget.isDarkMode
                            ? [
                                Colors.blue.withOpacity(0.2),
                                Colors.blue.withOpacity(0.05),
                              ]
                            : [
                                Colors.blue.withOpacity(0.3),
                                Colors.blue.withOpacity(0.1),
                              ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                          strokeWidth: 2,
                          strokeColor: widget.isDarkMode ? Colors.blue[300]! : Colors.blue,
                        );
                      },
                    ),
                    gradient: LinearGradient(
                      colors: widget.isDarkMode
                          ? [Colors.blue[400]!, Colors.blue[200]!]
                          : [Colors.blue[700]!, Colors.lightBlue[400]!],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String period) {
    bool isSelected = _selectedPeriod == period;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: widget.isDarkMode
                      ? [Colors.blue[600]!, Colors.blue[400]!]
                      : [Colors.blue[500]!, Colors.lightBlue[700]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          period,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isSelected ? Colors.white : _getSecondaryColor(),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildDrinkTypesSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getContainerColor(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Drink Types Breakdown',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _getPrimaryColor(),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.blue.withOpacity(widget.isDarkMode ? 0.1 : 0.2),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        var totals = _getDrinkTypeTotals();
                        var keys = totals.keys.toList();
                        if (value.toInt() < keys.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              keys[value.toInt()],
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: _getSecondaryColor(),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                      reservedSize: 40,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}ml',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: _getSecondaryColor(),
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                      reservedSize: 50,
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.3),
                    width: 1,
                  ),
                ),
                barGroups: _getBarGroups(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  color: Colors.orange[700],
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Most consumed: ${_getMostFrequentDrink()}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _getPrimaryColor(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _getChartData() {
    List<FlSpot> spots = [];
    DateTime now = DateTime.now();

    if (_selectedPeriod == 'Week') {
      DateTime startOfWeek = _getStartOfWeek(now);
      for (int i = 0; i < 7; i++) {
        DateTime date = startOfWeek.add(Duration(days: i));
        double dailyTotal = _getDailyTotal(date);
        spots.add(FlSpot(i.toDouble(), dailyTotal));
      }
    } else {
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
    int daysFromMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day).subtract(Duration(days: daysFromMonday));
  }

  String _getBottomTitle(int index) {
    if (_selectedPeriod == 'Week') {
      DateTime startOfWeek = _getStartOfWeek(DateTime.now());
      DateTime date = startOfWeek.add(Duration(days: index));
      return DateFormat('E').format(date);
    } else {
      DateTime monthDate = DateTime(DateTime.now().year, index + 1, 1);
      return DateFormat('MMM').format(monthDate);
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
              borderRadius: BorderRadius.circular(4),
              gradient: LinearGradient(
                colors: [
                  _getDrinkColor(key),
                  _getDrinkColor(key).withOpacity(0.7),
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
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
        return widget.isDarkMode ? Colors.blue[300]! : Colors.blue;
      case 'Coffee':
        return widget.isDarkMode ? Colors.brown[300]! : Colors.brown;
      case 'Tea':
        return widget.isDarkMode ? Colors.orange[300]! : Colors.orange;
      case 'Soda':
        return widget.isDarkMode ? Colors.red[300]! : Colors.red;
      case 'Juice':
        return widget.isDarkMode ? Colors.green[300]! : Colors.green;
      case 'Milk':
        return widget.isDarkMode ? Colors.grey[300]! : Colors.grey;
      default:
        return widget.isDarkMode ? Colors.blue[300]! : Colors.blue;
    }
  }
}