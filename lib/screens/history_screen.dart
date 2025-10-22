import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/water_entry.dart';

class HistoryScreen extends StatelessWidget {
  final List<WaterEntry> history;
  final bool isDarkMode;

  const HistoryScreen({Key? key, required this.history, required this.isDarkMode}) : super(key: key);

  Color _getBackgroundColor() {
    return isDarkMode ? Color(0xFF121212) : Colors.white;
  }

  Color _getCardColor() {
    return isDarkMode ? Color(0xFF1E1E1E) : Colors.white;
  }

  Color _getPrimaryColor() {
    return isDarkMode ? Colors.blue[300]! : Colors.blue[900]!;
  }

  Color _getSecondaryColor() {
    return isDarkMode ? Colors.grey[300]! : Colors.blue[800]!;
  }

  Color _getAccentColor() {
    return isDarkMode ? Colors.blue[400]! : Colors.blue[700]!;
  }

  Color _getContainerColor() {
    return isDarkMode ? Color(0xFF2D2D2D) : Colors.blue[50]!;
  }

  Color _getIconBackgroundColor() {
    return isDarkMode ? Colors.blue[800]!.withOpacity(0.3) : Colors.blue[100]!;
  }

  @override
  Widget build(BuildContext context) {
    // Group entries by day
    Map<String, List<WaterEntry>> dailyEntries = {};
    Map<String, double> dailyTotals = {};

    for (var entry in history) {
      String date = DateFormat('yyyy-MM-dd').format(entry.dateTime);
      if (!dailyEntries.containsKey(date)) {
        dailyEntries[date] = [];
        dailyTotals[date] = 0.0;
      }
      dailyEntries[date]!.add(entry);
      dailyTotals[date] = dailyTotals[date]! + entry.amount;
    }

    // Convert to list and sort by date (newest first)
    var sortedEntries = dailyTotals.entries.toList();
    sortedEntries.sort((a, b) => b.key.compareTo(a.key));

    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: Column(
          children: [
            // App Header
            _buildAppHeader(),
            
            const SizedBox(height: 16),

            // Summary Card
            if (sortedEntries.isNotEmpty) _buildSummaryCard(sortedEntries),

            const SizedBox(height: 16),

            // History List
            Expanded(
              child: sortedEntries.isEmpty
                  ? _buildEmptyState()
                  : _buildHistoryList(sortedEntries, dailyEntries),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'History 📝',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your drinking history',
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
              gradient: isDarkMode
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
                  color: Colors.blue.withOpacity(isDarkMode ? 0.3 : 0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.history_outlined,
              color: isDarkMode ? Colors.blue[200] : Colors.blue[700],
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(List<MapEntry<String, double>> sortedEntries) {
    int totalDays = sortedEntries.length;
    double totalWater = sortedEntries.fold(0.0, (sum, entry) => sum + entry.value);
    double averageDaily = totalDays > 0 ? totalWater / totalDays : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getContainerColor(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(isDarkMode ? 0.2 : 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(isDarkMode ? 0.2 : 0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Days', '$totalDays', Icons.calendar_today_outlined),
          _buildSummaryItem('Total', '${totalWater.toInt()}ml', Icons.local_drink_outlined),
          _buildSummaryItem('Average', '${averageDaily.toInt()}ml', Icons.timeline_outlined),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getIconBackgroundColor(),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: _getAccentColor(),
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: _getPrimaryColor(),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: _getSecondaryColor(),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: _getContainerColor(),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.water_drop_outlined,
            size: 60,
            color: isDarkMode ? Colors.blue[400] : Colors.blue[300],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'No History Yet',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: _getPrimaryColor(),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            'Start tracking your water intake to see your history here! 💧',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: _getSecondaryColor(),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryList(
      List<MapEntry<String, double>> sortedEntries,
      Map<String, List<WaterEntry>> dailyEntries) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: sortedEntries.length,
      itemBuilder: (context, index) {
        var entry = sortedEntries[index];
        DateTime date = DateTime.parse(entry.key);
        String formattedDate = DateFormat('MMM dd, yyyy').format(date);
        String dayName = DateFormat('EEEE').format(date);
        var entriesForDay = dailyEntries[entry.key]!;
        
        // Get drink type distribution
        Map<String, int> drinkCounts = {};
        for (var drinkEntry in entriesForDay) {
          drinkCounts[drinkEntry.drinkType] = (drinkCounts[drinkEntry.drinkType] ?? 0) + 1;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: _getCardColor(),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(isDarkMode ? 0.1 : 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: Colors.blue.withOpacity(isDarkMode ? 0.1 : 0.1),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                // Optional: Show detailed view for the day
              },
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formattedDate,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _getPrimaryColor(),
                              ),
                            ),
                            Text(
                              dayName,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: _getSecondaryColor(),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDarkMode
                                  ? [Colors.blue[600]!, Colors.blue[400]!]
                                  : [Colors.blue[500]!, Colors.lightBlue[700]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${entry.value.toInt()} ml',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Drink types summary
                    if (drinkCounts.isNotEmpty) ...[
                      Text(
                        'Drinks:',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _getSecondaryColor(),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: drinkCounts.entries.map((drinkEntry) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getDrinkColor(drinkEntry.key)
                                  .withOpacity(isDarkMode ? 0.2 : 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _getDrinkColor(drinkEntry.key)
                                    .withOpacity(isDarkMode ? 0.4 : 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getDrinkIcon(drinkEntry.key),
                                  size: 12,
                                  color: _getDrinkColor(drinkEntry.key),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${drinkEntry.value}x ${drinkEntry.key}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: _getDrinkColor(drinkEntry.key),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    // Number of drinks
                    const SizedBox(height: 8),
                    Text(
                      '${entriesForDay.length} drinks total',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: _getSecondaryColor(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getDrinkColor(String drinkType) {
    switch (drinkType) {
      case 'Water':
        return isDarkMode ? Colors.blue[300]! : Colors.blue;
      case 'Coffee':
        return isDarkMode ? Colors.brown[300]! : Colors.brown;
      case 'Tea':
        return isDarkMode ? Colors.orange[300]! : Colors.orange;
      case 'Soda':
        return isDarkMode ? Colors.red[300]! : Colors.red;
      case 'Juice':
        return isDarkMode ? Colors.green[300]! : Colors.green;
      case 'Milk':
        return isDarkMode ? Colors.grey[300]! : Colors.grey;
      default:
        return isDarkMode ? Colors.blue[300]! : Colors.blue;
    }
  }

  IconData _getDrinkIcon(String drinkType) {
    switch (drinkType) {
      case 'Water':
        return Icons.water_drop_outlined;
      case 'Coffee':
        return Icons.coffee_outlined;
      case 'Tea':
        return Icons.emoji_food_beverage_outlined;
      case 'Soda':
        return Icons.local_bar_outlined;
      case 'Juice':
        return Icons.local_drink_outlined;
      case 'Milk':
        return Icons.local_cafe_outlined;
      default:
        return Icons.water_drop_outlined;
    }
  }
}