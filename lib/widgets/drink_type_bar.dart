import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/water_entry.dart';

class DrinkTypeBar extends StatelessWidget {
  final List<WaterEntry> history;

  const DrinkTypeBar({Key? key, required this.history}) : super(key: key);

  // Color mapping for drink types (matching drink_selection_dialog.dart)
  final Map<String, Color> drinkColors = const {
    'Water': Colors.blue,
    'Coffee': Colors.brown,
    'Tea': Color(0xFF8B4513),
    'Soda': Colors.red,
    'Juice': Colors.orange,
    'Milk': Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    // Calculate totals per drink type
    Map<String, double> drinkTotals = {};
    double totalMl = 0.0;

    for (var entry in history) {
      if (!entry.isReset) {
        drinkTotals[entry.drinkType] = (drinkTotals[entry.drinkType] ?? 0.0) + entry.amount;
        totalMl += entry.amount;
      }
    }

    if (totalMl == 0.0) {
      return Container(); // No data to show
    }

    // Sort drink types by total amount descending
    var sortedDrinks = drinkTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Drink Breakdown',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          const SizedBox(height: 16),
          // Stacked bar
          Container(
            height: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: Row(
              children: sortedDrinks.map((entry) {
                double percentage = entry.value / totalMl;
                return Expanded(
                  flex: (percentage * 100).toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: drinkColors[entry.key] ?? Colors.grey,
                      borderRadius: percentage == 1.0
                          ? BorderRadius.circular(10)
                          : BorderRadius.only(
                              topLeft: sortedDrinks.first == entry ? Radius.circular(10) : Radius.zero,
                              bottomLeft: sortedDrinks.first == entry ? Radius.circular(10) : Radius.zero,
                              topRight: sortedDrinks.last == entry ? Radius.circular(10) : Radius.zero,
                              bottomRight: sortedDrinks.last == entry ? Radius.circular(10) : Radius.zero,
                            ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: sortedDrinks.map((entry) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: drinkColors[entry.key] ?? Colors.grey,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${entry.key}: ${entry.value.toInt()} ml',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.blue[800],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Text(
            'Total: ${totalMl.toInt()} ml',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
        ],
      ),
    );
  }
}
